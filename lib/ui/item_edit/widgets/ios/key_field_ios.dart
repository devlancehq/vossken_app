import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/item/field_value.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/labeled_field_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/small_button_ios.dart';
import '../field_form.dart';
import '../field_text.dart';

/// A key to type or paste, or the file it is from.
class KeyFieldIos extends StatelessWidget {
  const KeyFieldIos({super.key, required this.form});

  final FieldFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = form.kind;
    final viewModel = form.viewModel;
    final file = viewModel.file;
    final error = viewModel.keyError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (file == null)
          LabeledFieldIos(
            label: kind.title(l10n),
            child: PasswordFieldIos(
              label: kind.title(l10n),
              secretName: kind.inText(l10n),
              icon: kind.icon.ios,
              placeholder: l10n.fieldKeyHint,
              maxLines: 4,
              controller: form.value,
              focusNode: form.valueFocus,
              autofocus: true,
              keyboardType: kind.keyboard,
              obscured: viewModel.obscured,
              onToggleObscured: form.toggleObscured,
              onChanged: viewModel.setValue,
              textInputAction: TextInputAction.done,
              onEditingComplete: form.submit,
            ),
          )
        else
          _FileCard(file: file, onRemove: form.removeFile),
        const SizedBox(height: 6),
        Semantics(
          liveRegion: error != null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SectionCaptionIos(
              error != null
                  ? keyErrorText(l10n, error)
                  : file != null
                  ? l10n.fieldKeyFileHelp(formatSize(l10n, file.size))
                  : l10n.fieldKeyHelp,
              color:
                  (error == null
                          ? IosTheme.supportingText
                          : CupertinoColors.systemRed)
                      .resolveFrom(context),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SmallButtonIos(
            icon: CupertinoIcons.doc,
            label: file == null
                ? l10n.fieldKeyUseFile
                : l10n.fieldKeyChooseFile,
            onPressed: () => unawaited(form.pickFile()),
          ),
        ),
      ],
    );
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({required this.file, required this.onRemove});

  final KeyValue file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          context,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(CupertinoIcons.doc_text, size: 24, color: theme.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  Text(
                    l10n.fieldKeyFile,
                    style: theme.textTheme.footnote.copyWith(
                      color: CupertinoColors.secondaryLabel.resolveFrom(
                        context,
                      ),
                    ),
                  ),
                  Text(
                    file.fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.textStyle.copyWith(height: 22 / 17),
                  ),
                ],
              ),
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            minimumSize: const Size.square(44),
            onPressed: onRemove,
            child: Icon(
              CupertinoIcons.xmark,
              size: 20,
              semanticLabel: l10n.fieldKeyRemoveFile,
            ),
          ),
        ],
      ),
    );
  }
}
