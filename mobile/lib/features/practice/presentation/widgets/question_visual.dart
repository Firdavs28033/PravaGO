import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../core/content/content_providers.dart';
import '../../../../core/widgets/motion.dart';
import '../../domain/content.dart';
import '../../domain/scene.dart';
import '../animation/prepared_scene.dart';
import '../animation/scene_player.dart';
import 'question_image.dart';

/// Top of a question card: the picture until the question is answered, then
/// its animation if it has one. A question without an animation, or one whose
/// animation cannot be shown, just keeps the picture.
class QuestionVisual extends ConsumerStatefulWidget {
  QuestionVisual({required this.question, required this.answered})
    : super(key: ValueKey('visual-${question.revisionId}'));

  final PracticeQuestion question;
  final bool answered;

  @override
  ConsumerState<QuestionVisual> createState() => _QuestionVisualState();
}

class _QuestionVisualState extends ConsumerState<QuestionVisual>
    with AutomaticKeepAliveClientMixin {
  /// More detail than this is not visible on a phone but costs memory.
  static const _maxPixelWidth = 1080.0;

  PreparedScene? _scene;
  bool _requested = false;

  /// Reading on to the explanation must not restart the animation.
  @override
  bool get wantKeepAlive => _scene != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadIfNeeded();
  }

  @override
  void didUpdateWidget(QuestionVisual old) {
    super.didUpdateWidget(old);
    _loadIfNeeded();
  }

  @override
  void dispose() {
    _scene?.dispose();
    super.dispose();
  }

  void _loadIfNeeded() {
    final animation = widget.question.animation;
    if (!widget.answered || animation == null || _requested) return;
    _requested = true;
    final media = MediaQuery.of(context);
    final width = media.size.width.clamp(0.0, PgSize.maxContentWidth);
    _load(
      animation,
      (width * media.devicePixelRatio).clamp(1.0, _maxPixelWidth).round(),
    );
  }

  Future<void> _load(QuestionAnimation animation, int pixelWidth) async {
    final PreparedScene scene;
    try {
      final repo = await ref.read(contentRepositoryProvider.future);
      final sprites = await repo!.animationSprites(
        animation.scene.sprites.keys,
      );
      if (!mounted) return;
      scene = await PreparedScene.prepare(
        animation.scene,
        sprites,
        pixelWidth: pixelWidth,
      );
    } on Object catch (e) {
      // The test goes on with the picture.
      if (kDebugMode) debugPrint('Animation not shown: $e');
      return;
    }
    // The learner may have moved on to the next question already.
    if (!mounted) return scene.dispose();
    setState(() => _scene = scene);
    updateKeepAlive();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  /// Long questions are answered further down; bring the animation into view.
  void _reveal() {
    if (!mounted) return;
    Scrollable.ensureVisible(
      context,
      duration: PgMotionScope.duration(context, PgMotion.component),
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final media = widget.question.media;
    final picture = media == null ? null : QuestionImage(media: media);
    final scene = _scene;
    if (scene == null && picture == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: PgSpace.md),
      child: scene == null
          ? picture
          : ScenePlayer(
              scene: scene,
              note: widget.question.animation!.note,
              original: picture,
            ),
    );
  }
}
