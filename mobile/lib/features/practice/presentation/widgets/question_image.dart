import 'dart:typed_data';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../l10n/gen/app_localizations.dart';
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
    child: isWebp(media.bytes) ? _raster(context) : _svg(context),
  );

  /// A preview may have pictures nobody has described yet; a screen reader
  /// must still hear that there is one.
  String _label(BuildContext context) => media.alt.isNotEmpty
      ? media.alt
      : AppLocalizations.of(context).questionImageUndescribed;

  Widget _svg(BuildContext context) => SizedBox(
    height: _svgHeight,
    child: SvgPicture.memory(
      media.bytes,
      fit: BoxFit.cover,
      semanticsLabel: _label(context),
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
        semanticLabel: _label(context),
        errorBuilder: (context, _, _) => Padding(
          padding: const EdgeInsets.all(PgSpace.md),
          child: Text(_label(context), textAlign: TextAlign.center),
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
