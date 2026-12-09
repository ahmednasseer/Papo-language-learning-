import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

final FutureProviderFamily<String?, String> _imagePathProvider = FutureProvider
    .autoDispose
    .family<String?, String>(
      (ref, path) => ref.watch(contentFilesProvider).localPath(path),
    );

/// A picture from the downloaded curriculum (ADR-0012). Until the file is
/// there it keeps its size with a quiet placeholder, so nothing jumps.
class ContentImage extends ConsumerWidget {
  const new({required this.path, required this.size, super.key});

  /// Logical path from the pack, e.g. `images/kaffee.svg`.
  final String path;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(_imagePathProvider(path)).value;
    final placeholder = SizedBox.square(
      dimension: size,
      child: PapoIcon(PapoIcons.image, color: context.colors.inkMuted),
    );
    if (file == null) return placeholder;
    return path.endsWith('.svg')
        ? SvgPicture.file(
            File(file),
            width: size,
            height: size,
            placeholderBuilder: (_) => placeholder,
          )
        : Image.file(
            File(file),
            width: size,
            height: size,
            errorBuilder: (_, _, _) => placeholder,
          );
  }
}
