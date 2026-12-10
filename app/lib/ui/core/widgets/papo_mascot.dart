import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/svga/svga_view.dart';
import 'package:rive/rive.dart' as rive;

/// Papo's moods («Papo صاحبك مش أداة», ADR-0023): his face shows every
/// feeling, and he never blames the learner («Papo عمره ما يحسّس بالذنب»).
///
/// Papo is the wolf pup (ADR-0026, ADR-0031); the old parrot file is gone.
/// Until the core scene gets a `mood` view model, [riveValue] is kept for
/// that model and the moods show as the core scene plus a short SVGA effect
/// on top («Rive للشخصية وSVGA للأيقونات»).
enum PapoMood {
  idle(0),
  happy(1),
  sad(2),
  think(3),
  celebrate(4),
  wave(5),
  shy(6),
  sleep(7),
  listen(3),
  laugh(4),
  dance(4, effect: 'mood_confetti'),
  proud(1),
  love(1, effect: 'mood_hearts'),
  wow(4),
  cry(2, effect: 'mood_tears'),
  angry(3, effect: 'mood_steam'),
  sleepy(7, effect: 'mood_zzz');

  new(this.riveValue, {this.effect});
  final double riveValue;

  /// An SVGA loop drawn over Papo, or none.
  final String? effect;

  /// The mood names the server may send with a reply (`mood` in /v1/ai/chat).
  static PapoMood? fromServer(Object? raw) => switch (raw) {
    'happy' => happy,
    'laugh' => laugh,
    'dance' => dance,
    'proud' => proud,
    'love' => love,
    'wow' => wow,
    'think' => think,
    'sad' => sad,
    'cry' => cry,
    'angry' => angry,
    'sleepy' => sleepy,
    'shy' => shy,
    'wave' => wave,
    _ => null,
  };
}

/// The v5 wolf scenes (`rive/papo-wolf/scenes/`, copied to `assets/rive/`).
/// Each file has artboard `Papo` and state machine `Main`.
///
/// [core] loops idle/talk/listen through the bool inputs `talking` and
/// `listening`; [hug], [peek] and [celebrate] play once and hold their last
/// frame. [chest] and [flame] wait in a loop until the bool input `go`
/// ([PapoMascot.play]) turns on, play their moment, then loop a calm end pose
/// («مفيش وقفة ميتة»). [bird] is the map's small friend, always looping.
///
/// [still] is the picture for reduced motion and a failed load before `go`;
/// [endStill] after it («بديل تقليل الحركة», «صورة Papo الثابتة شفافة»).
enum PapoScene {
  core('assets/rive/papo_core.riv'),

  /// The welcome-back «رجعت!» hug (4.2 s).
  hug('assets/rive/papo_hug.riv'),

  /// Papo peeks at a correct answer (1.3 s).
  peek('assets/rive/papo_peek.riv'),

  /// Lesson-end celebration, 1.5 s and done («احتفال قصير»).
  celebrate('assets/rive/papo_celebrate.riv'),

  /// The unit chest: it bobs, then opens with light and the promised gems
  /// (2.5 s), then Papo stays proud («الصندوق محتواه باين»).
  chest(
    'assets/rive/papo_chest.riv',
    still: 'assets/images/papo_chest_closed.png',
    endStill: 'assets/images/papo_chest.png',
  ),

  /// The streak flame: a dark flame with an ember, then it lights and Papo
  /// hugs it (2.6 s), then the hug breathes.
  flame(
    'assets/rive/papo_flame.riv',
    still: 'assets/images/papo_flame_dark.png',
    endStill: 'assets/images/papo_flame.png',
  ),

  /// A sparrow beside the map path: pecks, hops, blinks (4.4 s loop).
  bird(
    'assets/rive/papo_bird.riv',
    still: 'assets/images/papo_bird.png',
    endStill: 'assets/images/papo_bird.png',
  );

  new(
    this.asset, {
    this.still = 'assets/images/papo.png',
    this.endStill = 'assets/images/papo.png',
  });
  final String asset;
  final String still;
  final String endStill;

  /// Scenes that wait for [PapoMascot.play].
  bool get waits => this == chest || this == flame;
}

/// How the mascot is drawn. Tests and "reduce motion" use the still image.
enum MascotRenderer { rive, still }

final mascotRendererProvider = Provider<MascotRenderer>(
  (ref) => MascotRenderer.rive,
);

/// Papo, the wolf pup («شخصية Papo»), drawn with Rive («Rive للشخصية وSVGA
/// للأيقونات»).
///
/// Short moods that never compete with the content («حركة Papo قصيرة»). With
/// reduced
/// motion Papo is a still picture («مدد الحركة»).
class PapoMascot extends ConsumerStatefulWidget {
  const new({
    required this.size,
    this.mood = PapoMood.idle,
    this.talking = false,
    this.listening = false,
    this.scene,
    this.play = false,
    this.semanticLabel,
    super.key,
  });

  /// For [PapoScene.chest] and [PapoScene.flame]: start the moment.
  final bool play;

  final double size;
  final PapoMood mood;
  final bool talking;
  final bool listening;

  /// A one-shot moment ([PapoScene.hug], [PapoScene.peek],
  /// [PapoScene.celebrate]) shown instead of [mood]. `null` means the looping
  /// [PapoScene.core].
  final PapoScene? scene;

  /// `null` keeps Papo decorative and hidden from screen readers.
  final String? semanticLabel;

  @override
  ConsumerState<PapoMascot> createState() => _PapoMascotState();
}

class _PapoMascotState extends ConsumerState<PapoMascot> {
  rive.FileLoader? _loader;
  String? _loaderAsset;
  rive.ViewModelInstance? _vm;
  rive.RiveWidgetController? _controller;

  PapoScene get _scene => widget.scene ?? PapoScene.core;

  rive.FileLoader _fileLoader(String asset) {
    if (_loaderAsset != asset) {
      _loader?.dispose();
      _vm = null;
      _controller = null;
      _loaderAsset = asset;
      _loader = rive.FileLoader.fromAsset(
        asset,
        riveFactory: rive.Factory.rive,
      );
    }
    return _loader!;
  }

  void _push() {
    _vm?.number('mood')?.value = widget.mood.riveValue;
    final sm = _controller?.stateMachine;
    if (sm != null && _scene == PapoScene.core) {
      // The v5 scenes use state-machine inputs, not a view model yet.
      // ignore: deprecated_member_use
      sm.boolean('talking')?.value = widget.talking;
      // Same: state-machine input until the scene gets a view model.
      // ignore: deprecated_member_use
      sm.boolean('listening')?.value =
          widget.listening || widget.mood == PapoMood.listen;
    }
    if (sm != null && _scene.waits) {
      // Same: the moment's `go` input is a state-machine bool.
      // ignore: deprecated_member_use
      sm.boolean('go')?.value = widget.play;
    }
  }

  @override
  void didUpdateWidget(PapoMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood ||
        oldWidget.talking != widget.talking ||
        oldWidget.listening != widget.listening ||
        oldWidget.play != widget.play) {
      _push();
    }
  }

  @override
  void dispose() {
    _loader?.dispose();
    super.dispose();
  }

  Widget _still() => Image.asset(
    _scene.waits && widget.play ? _scene.endStill : _scene.still,
    width: widget.size,
    height: widget.size * 1.1,
    fit: BoxFit.contain,
  );

  /// Reduced motion shows the moment's end pose with a fade of 150 ms at most
  /// («بديل تقليل الحركة»); no jumps or loops next to text («ممنوع مع تقليل
  /// الحركة»).
  Widget _reducedStill() => widget.scene == null
      ? _still()
      : TweenAnimationBuilder<double>(
          key: ValueKey(widget.play),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 150),
          builder: (context, t, child) => Opacity(opacity: t, child: child),
          child: _still(),
        );

  @override
  Widget build(BuildContext context) {
    final useStill =
        ref.watch(mascotRendererProvider) == MascotRenderer.still ||
        context.motion.reduced;
    final child = SizedBox(
      width: widget.size,
      height: widget.size * 1.1,
      child: useStill
          ? _reducedStill()
          : rive.RiveWidgetBuilder(
              key: ValueKey(_scene),
              fileLoader: _fileLoader(_scene.asset),
              stateMachineSelector: rive.StateMachineSelector.byName('Main'),
              onLoaded: (state) {
                _vm = state.viewModelInstance;
                _controller = state.controller;
                _push();
              },
              builder: (context, state) => switch (state) {
                rive.RiveLoaded(:final controller) => rive.RiveWidget(
                  controller: controller,
                ),
                // A broken or missing file never breaks the screen.
                rive.RiveFailed() => _still(),
                rive.RiveLoading() => const SizedBox.shrink(),
              },
            ),
    );
    final effect = widget.mood.effect;
    final withEffect = effect == null || useStill || !SvgaIcon.enabled
        ? child
        : Stack(
            clipBehavior: Clip.none,
            children: [
              child,
              Positioned.fill(
                child: IgnorePointer(
                  child: SvgaIcon(
                    effect,
                    fallback: PapoIcons.star,
                    size: widget.size,
                  ),
                ),
              ),
            ],
          );
    final label = widget.semanticLabel;
    return label == null
        ? ExcludeSemantics(child: withEffect)
        : Semantics(image: true, label: label, child: withEffect);
  }
}
