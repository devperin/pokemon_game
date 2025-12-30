import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flame/effects.dart'; // Added missing import
import 'package:flutter/material.dart';

class EffectsGame extends FlameGame {
  @override
  Color backgroundColor() => const Color(0x00000000); // Transparent background

  @override
  Future<void> onLoad() async {
    // Load any assets here if needed
  }

  void playAttackAnimation(Vector2 start, Vector2 end, Color color) {
    add(AttackProjectile(start: start, end: end, color: color));
  }

  void playDamageEffect(Vector2 position) {
    add(
      ParticleSystemComponent(
        position: position,
        particle: Particle.generate(
          count: 20,
          lifespan: 0.5,
          generator: (i) => AcceleratedParticle(
            acceleration: Vector2(0, 200),
            speed: Vector2(
              (Random().nextDouble() - 0.5) * 200,
              (Random().nextDouble() - 0.5) * 200,
            ),
            position: Vector2.zero(),
            child: CircleParticle(
              radius: 4,
              paint: Paint()..color = Colors.white,
            ),
          ),
        ),
      ),
    );
    // Camera shake using MoveEffect on viewfinder
    camera.viewfinder.add(
      MoveEffect.by(
        Vector2(5, 5),
        EffectController(
          duration: 0.05,
          reverseDuration: 0.05,
          repeatCount: 4,
        ),
      ),
    );
  }

  void playTurnTransition(bool isUserTurn) {
    // Simple overlay flash
    add(
      RectangleComponent(
        size: size,
        paint: Paint()
          ..color = (isUserTurn ? Colors.blue : Colors.red).withOpacity(0.3),
      )..add(
          OpacityEffect.fadeOut(
            EffectController(duration: 0.5),
            onComplete: () => removeFromParent(),
          ),
        ),
    );
  }

  void showActiveCardGlow(Vector2 position, Vector2 size) {
    // Remove existing glows
    children.whereType<GlowEffect>().forEach((e) => e.removeFromParent());

    add(GlowEffect(position: position, size: size));
  }
}

class AttackProjectile extends PositionComponent {
  final Vector2 start;
  final Vector2 end;
  final Color color;
  final double speed = 1000.0;
  late Vector2 direction;

  AttackProjectile({
    required this.start,
    required this.end,
    required this.color,
  }) : super(position: start, size: Vector2(20, 20), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    direction = (end - start).normalized();
    // Simple visual: a circle
    add(CircleComponent(radius: 10, paint: Paint()..color = color));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += direction * speed * dt;

    if (position.distanceTo(start) >= start.distanceTo(end)) {
      removeFromParent();
    }
  }
}

class GlowEffect extends PositionComponent {
  GlowEffect({required Vector2 position, required Vector2 size})
      : super(position: position, size: size, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(
      RectangleComponent(
        size: size,
        paint: Paint()
          ..color = Colors.yellow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      ),
    );

    add(
      OpacityEffect.to(
        0.2,
        EffectController(
          duration: 0.8,
          reverseDuration: 0.8,
          infinite: true,
        ),
      ),
    );
  }
}
