cmake_minimum_required(VERSION 3.22.1)
project(vossken_credentials_jni C)

add_library(vossken_credentials_jni SHARED vossken_credentials_jni.c)
target_compile_options(vossken_credentials_jni PRIVATE
  -Wall -Wextra -Werror -fstack-protector-strong -D_FORTIFY_SOURCE=2 -fvisibility=hidden)
target_link_libraries(vossken_credentials_jni dl)
# 16 KB page size devices (Android 15+).
target_link_options(vossken_credentials_jni PRIVATE "-Wl,-z,max-page-size=16384" "-Wl,-z,relro,-z,now")
