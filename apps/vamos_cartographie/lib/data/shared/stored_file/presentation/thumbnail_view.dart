import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:vamos_cartographie/data/shared/stored_file/injection/stored_file_queries.dart';
import "widgets/widgets.dart";

import 'dart:io';

class ThumbnailView extends ConsumerWidget {
  final StoredFileId fileId;
  final double size;
  final VoidCallback? onTap;
  final VoidCallback? onRetry;

  const ThumbnailView({
    super.key,
    required this.fileId,
    required this.size,
    this.onTap,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(storeFileProvider(fileId));
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              switch (file) {
                StoredFilePatchModel(:final File file) => Image.file(
                  file,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, track) => ThumbnailError(),
                ),
                StoredFileRemoteModel(:final String url) => Image.network(
                  url,
                  fit: BoxFit.cover,
                  loadingBuilder: (_, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const ThumbnailLoading();
                  },
                  errorBuilder: (context, error, track) {
                    print("Error dans le thumbnail $error");
                    return ThumbnailError();
                  },
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}
