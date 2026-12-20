import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:vamos_cartographie/core/services/app_services.dart';
import 'package:vamos_cartographie/data/data.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/user_session_providers.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/screens/shared/stored_file/presentation.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _bioController;

  File? _selectedProfilePicture;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    final profile = ref.read(meProvider).value?.profile;

    _bioController = TextEditingController(text: profile?.bio ?? '');

    _bioController.addListener(_clearErrorOnType);
  }

  void _clearErrorOnType() {
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
      });
    }
  }

  @override
  void dispose() {
    _bioController.removeListener(_clearErrorOnType);
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePicture() async {
    final file = await pickImage();

    if (file == null || !mounted) {
      return;
    }

    // Recadrer, tourner : quitter l'éditeur garde la photo choisie telle quelle.
    final edited = await editImage(context, file: file);

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedProfilePicture = edited ?? file;
      _errorMessage = null;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    StoredFileId? profilePictureId;

    /*
     * 1. Upload de la nouvelle photo si l'utilisateur en a sélectionné une.
     */
    if (_selectedProfilePicture != null) {
      final uploadResult = await ref
          .read(uploadServiceProvider)
          .upload(_selectedProfilePicture!);

      if (!mounted) {
        return;
      }

      final uploadFailure = uploadResult.fold((failure) => failure, (fileId) {
        profilePictureId = fileId;
        return null;
      });

      if (uploadFailure != null) {
        setState(() {
          _isSaving = false;
          _errorMessage = context.l10n.failure(uploadFailure);
        });

        return;
      }
    }

    /*
     * 2. Mise à jour du profil.
     *
     * MeNotifier met ensuite à jour meProvider avec le nouveau Me.
     */
    final failure = await ref
        .read(meProvider.notifier)
        .updateProfile(
          bio: _bioController.text.trim(),
          fileId: profilePictureId,
        );

    if (!mounted) {
      return;
    }

    if (failure != null) {
      setState(() {
        _isSaving = false;
        _errorMessage = context.l10n.failure(failure);
      });

      return;
    }

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(meProvider).value?.profile;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.editProfileTitle)),
      body: Form(
        key: _formKey,
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: ProfilePictureEditor(
                    imageUrl: profile?.profilePictureUrl,
                    previewFile: _selectedProfilePicture,
                    isLoading: _isSaving,
                    errorMessage: _errorMessage,
                    onPickImage: _pickProfilePicture,
                  ),
                ),

                // const SizedBox(height: 32),

                // TextFormField(
                //   controller: _profileNameController,
                //   enabled: !_isSaving,
                //   decoration: const InputDecoration(labelText: 'Nom du profil'),
                // ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _bioController,
                  maxLines: 5,
                  maxLength: 500,
                  enabled: !_isSaving,
                  decoration: InputDecoration(
                    labelText: context.l10n.bioLabel,
                    hintText: context.l10n.bioHint,
                    alignLabelWithHint: true,
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  _ErrorMessage(message: _errorMessage!),
                ],

                const SizedBox(height: 24),

                FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                      : Text(context.l10n.commonSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_outline, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(message, style: TextStyle(color: color, fontSize: 13)),
        ),
      ],
    );
  }
}
