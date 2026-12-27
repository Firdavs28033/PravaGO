import 'dart:typed_data';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../domain/content.dart';

/// Picture of a question: our own SVG scenes or a partner's WebP photo.
class QuestionImage extends StatelessWidget {
  const QuestionImage({super.key, required this.media});

  final MediaItem media;

  static const double _svgHeight = 160;
  static const double _maxRasterHeight = 280;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(PgRadius.md),
    child: isWebp(media.bytes) ? _raster(context) : _svg(),
  );

  Widget _svg() => SizedBox(
    height: _svgHeight,
    child: SvgPicture.memory(
      media.bytes,
      fit: BoxFit.cover,
      semanticsLabel: media.alt,
    ),
  );

  /// Never cropped: a sign at the edge can decide the answer. Decoded at the
  /// width it is shown at, which keeps memory low on 2 GB phones.
  Widget _raster(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: _maxRasterHeight),
    child: LayoutBuilder(
      builder: (context, box) => Image.memory(
        media.bytes,
        width: box.maxWidth,
        fit: BoxFit.contain,
        cacheWidth: (box.maxWidth * MediaQuery.devicePixelRatioOf(context))
            .round(),
        gaplessPlayback: true,
        semanticLabel: media.alt,
        errorBuilder: (context, _, _) => Padding(
          padding: const EdgeInsets.all(PgSpace.md),
          child: Text(media.alt, textAlign: TextAlign.center),
        ),
      ),
    ),
  );
}

/// RIFF container with a WEBP form type.
bool isWebp(Uint8List b) =>
    b.length > 12 &&
    String.fromCharCodes(b, 0, 4) == 'RIFF' &&
    String.fromCharCodes(b, 8, 12) == 'WEBP';
