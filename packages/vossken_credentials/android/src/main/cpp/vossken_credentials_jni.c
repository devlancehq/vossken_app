// Bridge between LibVossken.kt and libvossken, which the app bundles. The
// library is opened here with dlopen, so nothing links against it.
// - Inputs are copied, and the copies are zeroed right after the call.
// - Returned strings go back to vossken_free_string, which zeroes them.

#include <dlfcn.h>
#include <jni.h>
#include <pthread.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef char *(*fn_void)(void);
typedef char *(*fn_str)(char *);
typedef char *(*fn_h)(int64_t);
typedef char *(*fn_h_buf2)(int64_t, uint8_t *, size_t, uint8_t *, size_t);
typedef char *(*fn_h_buf)(int64_t, uint8_t *, size_t);
typedef char *(*fn_buf)(uint8_t *, size_t);
typedef void (*fn_free)(char *);

#define HANDLE_CALLS 7
#define PLAIN_CALLS 2

static struct {
  int ready;
  fn_free free_string;
  fn_void version;
  fn_str open;
  fn_h status;
  fn_h_buf2 unlock;
  fn_h_buf2 unlock_with_master_key;
  fn_h lock;
  fn_h close;
  fn_h_buf handle_calls[HANDLE_CALLS];
  fn_buf plain_calls[PLAIN_CALLS];
} lv;

static pthread_mutex_t lv_mutex = PTHREAD_MUTEX_INITIALIZER;

// In the order of LibVossken.CALL_*: first the calls that take a handle.
static const char *const handle_call_names[HANDLE_CALLS] = {
    "vossken_cred_candidates",
    "vossken_cred_fill",
    "vossken_passkey_create",
    "vossken_passkey_list",
    "vossken_passkey_get",
    "vossken_cred_save_matches",
    "vossken_cred_save",
};
static const char *const plain_call_names[PLAIN_CALLS] = {"vossken_assetlinks_check", "vossken_bio_rules"};

static void wipe(void *p, size_t n) {
  volatile uint8_t *v = (volatile uint8_t *)p;
  while (n--) *v++ = 0;
}

static int resolve(void *lib) {
#define SYM(field, name)                                  \
  do {                                                    \
    *(void **)(&lv.field) = dlsym(lib, name);             \
    if (lv.field == NULL) return 0;                       \
  } while (0)
  SYM(free_string, "vossken_free_string");
  SYM(version, "vossken_version");
  SYM(open, "vossken_open");
  SYM(status, "vossken_status");
  SYM(unlock, "vossken_unlock");
  SYM(unlock_with_master_key, "vossken_unlock_with_master_key");
  SYM(lock, "vossken_lock");
  SYM(close, "vossken_close");
#undef SYM
  for (int i = 0; i < HANDLE_CALLS; i++) {
    *(void **)(&lv.handle_calls[i]) = dlsym(lib, handle_call_names[i]);
    if (lv.handle_calls[i] == NULL) return 0;
  }
  for (int i = 0; i < PLAIN_CALLS; i++) {
    *(void **)(&lv.plain_calls[i]) = dlsym(lib, plain_call_names[i]);
    if (lv.plain_calls[i] == NULL) return 0;
  }
  return 1;
}

// Copies a Java byte[] into malloc'd memory (at least 1 byte, so the pointer is never NULL for
// an empty input; len stays 0). Returns NULL on failure. The caller zeroes + frees.
static uint8_t *copy_in(JNIEnv *env, jbyteArray arr, size_t *len) {
  if (arr == NULL) return NULL;
  jsize n = (*env)->GetArrayLength(env, arr);
  if (n < 0) return NULL;
  uint8_t *buf = malloc((size_t)n + 1);
  if (buf == NULL) return NULL;
  if (n > 0) (*env)->GetByteArrayRegion(env, arr, 0, n, (jbyte *)buf);
  buf[n] = 0;  // NUL-terminated too, for path strings
  if ((*env)->ExceptionCheck(env)) {
    wipe(buf, (size_t)n + 1);
    free(buf);
    return NULL;
  }
  *len = (size_t)n;
  return buf;
}

static void release(uint8_t *buf, size_t len) {
  if (buf == NULL) return;
  wipe(buf, len + 1);
  free(buf);
}

// Hands the core's string to Java as bytes, then frees (and zeroes) it in the core.
static jbyteArray take(JNIEnv *env, char *s) {
  if (s == NULL) return NULL;
  size_t n = strlen(s);
  jbyteArray out = NULL;
  if (n <= 64u * 1024u * 1024u) {
    out = (*env)->NewByteArray(env, (jsize)n);
    if (out != NULL) (*env)->SetByteArrayRegion(env, out, 0, (jsize)n, (const jbyte *)s);
  }
  lv.free_string(s);
  return out;
}

#define EXPORT JNIEXPORT __attribute__((visibility("default")))

EXPORT jboolean JNICALL Java_com_vossken_credentials_LibVossken_nativeLoad(JNIEnv *env, jobject thiz) {
  (void)env;
  (void)thiz;
  pthread_mutex_lock(&lv_mutex);
  if (!lv.ready) {
    void *lib = dlopen("libvossken.so", RTLD_NOW | RTLD_LOCAL);
    if (lib != NULL && resolve(lib)) {
      lv.ready = 1;
    } else {
      memset(&lv, 0, sizeof lv);
    }
  }
  jboolean ok = lv.ready ? JNI_TRUE : JNI_FALSE;
  pthread_mutex_unlock(&lv_mutex);
  return ok;
}

EXPORT jbyteArray JNICALL Java_com_vossken_credentials_LibVossken_nativeVersion(JNIEnv *env, jobject thiz) {
  (void)thiz;
  if (!lv.ready) return NULL;
  return take(env, lv.version());
}

EXPORT jbyteArray JNICALL Java_com_vossken_credentials_LibVossken_nativeOpen(JNIEnv *env, jobject thiz,
                                                                          jbyteArray path) {
  (void)thiz;
  if (!lv.ready) return NULL;
  size_t n = 0;
  uint8_t *p = copy_in(env, path, &n);
  if (p == NULL) return NULL;
  if (memchr(p, 0, n) != NULL) {  // an embedded NUL would cut the path
    release(p, n);
    return NULL;
  }
  jbyteArray out = take(env, lv.open((char *)p));
  release(p, n);
  return out;
}

EXPORT jbyteArray JNICALL Java_com_vossken_credentials_LibVossken_nativeStatus(JNIEnv *env, jobject thiz,
                                                                            jlong h) {
  (void)thiz;
  if (!lv.ready) return NULL;
  return take(env, lv.status((int64_t)h));
}

static jbyteArray two_buffers(JNIEnv *env, fn_h_buf2 fn, jlong h, jbyteArray a, jbyteArray b) {
  if (!lv.ready) return NULL;
  size_t na = 0, nb = 0;
  uint8_t *pa = copy_in(env, a, &na);
  uint8_t *pb = copy_in(env, b, &nb);
  jbyteArray out = NULL;
  if (pa != NULL && pb != NULL) out = take(env, fn((int64_t)h, pa, na, pb, nb));
  release(pa, na);
  release(pb, nb);
  return out;
}

EXPORT jbyteArray JNICALL Java_com_vossken_credentials_LibVossken_nativeUnlock(JNIEnv *env, jobject thiz,
                                                                            jlong h, jbyteArray pw,
                                                                            jbyteArray sk) {
  (void)thiz;
  return two_buffers(env, lv.unlock, h, pw, sk);
}

EXPORT jbyteArray JNICALL Java_com_vossken_credentials_LibVossken_nativeUnlockWithMasterKey(
    JNIEnv *env, jobject thiz, jlong h, jbyteArray mk, jbyteArray sk) {
  (void)thiz;
  return two_buffers(env, lv.unlock_with_master_key, h, mk, sk);
}

EXPORT jbyteArray JNICALL Java_com_vossken_credentials_LibVossken_nativeLock(JNIEnv *env, jobject thiz,
                                                                          jlong h) {
  (void)thiz;
  if (!lv.ready) return NULL;
  return take(env, lv.lock((int64_t)h));
}

EXPORT jbyteArray JNICALL Java_com_vossken_credentials_LibVossken_nativeClose(JNIEnv *env, jobject thiz,
                                                                           jlong h) {
  (void)thiz;
  if (!lv.ready) return NULL;
  return take(env, lv.close((int64_t)h));
}

// One JSON request (bytes, zeroed after the call) for the calls listed above.
EXPORT jbyteArray JNICALL Java_com_vossken_credentials_LibVossken_nativeCall(JNIEnv *env, jobject thiz,
                                                                          jint fn, jlong h,
                                                                          jbyteArray req) {
  (void)thiz;
  if (!lv.ready || fn < 0 || fn >= HANDLE_CALLS + PLAIN_CALLS) return NULL;
  size_t n = 0;
  uint8_t *p = copy_in(env, req, &n);
  if (p == NULL) return NULL;
  char *res = fn < HANDLE_CALLS ? lv.handle_calls[fn]((int64_t)h, p, n)
                              : lv.plain_calls[fn - HANDLE_CALLS](p, n);
  release(p, n);
  return take(env, res);
}
