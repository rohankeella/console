import '../../core/constants.dart';
import '../../models/input_packet.dart';

enum DpadDirection { up, down, left, right }

enum FaceButton { triangle, circle, cross, square }

enum ShoulderButton { l1, l2, r1, r2 }

enum SystemButton { share, options, ps, l3, r3 }

/// Maps PlayStation-style virtual controls to UniPlay wire-protocol masks & axes.
class InputMapper {
  const InputMapper._();

  static int dpadMask(DpadDirection direction) {
    switch (direction) {
      case DpadDirection.up:
        return GamepadButtonMask.dpadUp;
      case DpadDirection.down:
        return GamepadButtonMask.dpadDown;
      case DpadDirection.left:
        return GamepadButtonMask.dpadLeft;
      case DpadDirection.right:
        return GamepadButtonMask.dpadRight;
    }
  }

  static int faceMask(FaceButton button) {
    switch (button) {
      case FaceButton.cross:
        return GamepadButtonMask.a;
      case FaceButton.circle:
        return GamepadButtonMask.b;
      case FaceButton.square:
        return GamepadButtonMask.x;
      case FaceButton.triangle:
        return GamepadButtonMask.y;
    }
  }

  static int? shoulderMask(ShoulderButton button) {
    switch (button) {
      case ShoulderButton.l1:
        return GamepadButtonMask.lb;
      case ShoulderButton.r1:
        return GamepadButtonMask.rb;
      case ShoulderButton.l2:
      case ShoulderButton.r2:
        return null; // L2/R2 map to analog triggers.
    }
  }

  static int systemMask(SystemButton button) {
    switch (button) {
      case SystemButton.share:
        return GamepadButtonMask.back;
      case SystemButton.options:
        return GamepadButtonMask.start;
      case SystemButton.l3:
        return GamepadButtonMask.ls;
      case SystemButton.r3:
        return GamepadButtonMask.rs;
      case SystemButton.ps:
        return GamepadButtonMask.guide;
    }
  }

  static InputState applyButtonSet({
    required InputState base,
    required Set<DpadDirection> dpad,
    required Set<FaceButton> face,
    required Set<ShoulderButton> shoulders,
    required Set<SystemButton> system,
  }) {
    var mask = 0;
    for (final dir in dpad) {
      mask |= dpadMask(dir);
    }
    for (final btn in face) {
      mask |= faceMask(btn);
    }
    for (final sh in shoulders) {
      final bit = shoulderMask(sh);
      if (bit != null) mask |= bit;
    }
    for (final sys in system) {
      mask |= systemMask(sys);
    }

    return base.copyWith(
      buttons: mask,
      leftTrigger: shoulders.contains(ShoulderButton.l2) ? 1.0 : 0.0,
      rightTrigger: shoulders.contains(ShoulderButton.r2) ? 1.0 : 0.0,
    );
  }
}
