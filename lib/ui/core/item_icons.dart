import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;

import '../../domain/models/item/field_kind.dart';
import '../../domain/models/item/item_field.dart';
import '../../domain/models/item/item_icon.dart';

/// Each platform's own symbol for a kind of item.
extension ItemIconData on ItemIcon {
  IconData get android => switch (this) {
    ItemIcon.passkey => Icons.fingerprint,
    ItemIcon.key => Icons.key_outlined,
    ItemIcon.walletWords => Icons.account_balance_wallet_outlined,
    ItemIcon.password => Icons.password,
    ItemIcon.totp => Icons.lock_clock_outlined,
    ItemIcon.url => Icons.link,
    ItemIcon.pin => Icons.pin_outlined,
    ItemIcon.email => Icons.mail_outlined,
    ItemIcon.phone => Icons.call_outlined,
    ItemIcon.username => Icons.person_outlined,
    ItemIcon.text => Icons.text_fields,
    ItemIcon.note => Icons.notes,
    ItemIcon.date => Icons.calendar_today_outlined,
    ItemIcon.label => Icons.label_outlined,
  };

  IconData get ios => switch (this) {
    ItemIcon.passkey => CupertinoIcons.person_crop_circle_badge_checkmark,
    // Cupertino has no key.
    ItemIcon.key => Icons.key_outlined,
    ItemIcon.walletWords => CupertinoIcons.money_dollar_circle,
    ItemIcon.password => CupertinoIcons.pencil_ellipsis_rectangle,
    ItemIcon.totp => CupertinoIcons.clock,
    ItemIcon.url => CupertinoIcons.link,
    ItemIcon.pin => CupertinoIcons.number_square,
    ItemIcon.email => CupertinoIcons.mail,
    ItemIcon.phone => CupertinoIcons.phone,
    ItemIcon.username => CupertinoIcons.person,
    ItemIcon.text => CupertinoIcons.textformat,
    ItemIcon.note => CupertinoIcons.text_alignleft,
    ItemIcon.date => CupertinoIcons.calendar,
    ItemIcon.label => CupertinoIcons.tag,
  };

  IconData get desktop => switch (this) {
    ItemIcon.passkey => LucideIcons.userKey,
    ItemIcon.key => LucideIcons.keyRound,
    ItemIcon.walletWords => LucideIcons.wallet,
    ItemIcon.password => LucideIcons.rectangleEllipsis,
    ItemIcon.totp => LucideIcons.timer,
    ItemIcon.url => LucideIcons.link,
    ItemIcon.pin => LucideIcons.hash,
    ItemIcon.email => LucideIcons.mail,
    ItemIcon.phone => LucideIcons.phone,
    ItemIcon.username => LucideIcons.user,
    ItemIcon.text => LucideIcons.type,
    ItemIcon.note => LucideIcons.stickyNote,
    ItemIcon.date => LucideIcons.calendar,
    ItemIcon.label => LucideIcons.tag,
  };
}

/// How a field that can only be removed looks in a list.
extension ReadOnlyFieldLook on ItemField {
  bool get _isApp => kind == FieldKind.androidApp;

  String get readOnlyText => _isApp ? packageName : passkeyAccount;

  IconData get readOnlyAndroid =>
      _isApp ? Icons.smartphone : ItemIcon.passkey.android;

  IconData get readOnlyIos =>
      _isApp ? CupertinoIcons.device_phone_portrait : ItemIcon.passkey.ios;

  IconData get readOnlyDesktop =>
      _isApp ? LucideIcons.smartphone : ItemIcon.passkey.desktop;
}
