import 'package:flutter/widgets.dart';

/// The app's icons: Phosphor line icons in the light weight, which match the
/// thin strokes of the mockups. Feature code names icons here, never the icon
/// font, so the set can change in one place.
///
/// The font is bundled as `PhosphorLight` (see pubspec.yaml); the code points
/// are those of Phosphor Icons 2.1 (phosphor_flutter 2.1.0). Icons are drawn
/// as they are, never mirrored: the app is right-to-left only, and each
/// icon's direction below is already the right-to-left one.
abstract final class SunbulaIcons {
  static const String _family = 'PhosphorLight';

  /// A group of people: the students tab, a parent's children (`users`).
  static const IconData people = IconData(0xe4d6, fontFamily: _family);

  /// One person: the account tab, the parent role (`user`).
  static const IconData person = IconData(0xe4c2, fontFamily: _family);

  /// The arch of the class: the teacher's circle (`mosque`).
  static const IconData circle = IconData(0xecee, fontFamily: _family);

  /// The building: the manager's mosque (`house-line`).
  static const IconData mosque = IconData(0xe2c4, fontFamily: _family);

  /// A recitation record: the parent's recitations tab (`notebook`).
  static const IconData recitations = IconData(0xe34e, fontFamily: _family);

  /// An invitation message (`envelope-simple`).
  static const IconData invite = IconData(0xe218, fontFamily: _family);

  /// A password (`lock-simple`).
  static const IconData password = IconData(0xe308, fontFamily: _family);

  /// Onward, in right-to-left: points left (`caret-left`).
  static const IconData forward = IconData(0xe138, fontFamily: _family);

  /// Back, in right-to-left: points right (`caret-right`).
  static const IconData back = IconData(0xe13a, fontFamily: _family);

  /// A grade's star (`star`).
  static const IconData star = IconData(0xe46a, fontFamily: _family);

  /// No connection (`wifi-slash`).
  static const IconData noSignal = IconData(0xe4f2, fontFamily: _family);

  /// Something went wrong (`warning-circle`).
  static const IconData alert = IconData(0xe4e2, fontFamily: _family);

  /// Done, saved (`check`).
  static const IconData done = IconData(0xe182, fontFamily: _family);

  /// Closes a card (`x`).
  static const IconData close = IconData(0xe4f6, fontFamily: _family);

  /// Try again (`arrows-clockwise`).
  static const IconData retry = IconData(0xe094, fontFamily: _family);

  /// Adds something new: a circle, a student, a guardian (`plus`).
  static const IconData add = IconData(0xe3d4, fontFamily: _family);

  /// Edits (`pencil-simple`).
  static const IconData edit = IconData(0xe3b4, fontFamily: _family);

  /// Swaps one for another, such as a circle's teacher (`arrows-left-right`).
  static const IconData swap = IconData(0xe0a0, fontFamily: _family);

  /// Searches (`magnifying-glass`).
  static const IconData search = IconData(0xe30c, fontFamily: _family);

  /// Copies to the clipboard (`copy`).
  static const IconData copy = IconData(0xe1ca, fontFamily: _family);

  /// Sends over WhatsApp (`whatsapp-logo`).
  static const IconData whatsapp = IconData(0xe5d0, fontFamily: _family);

  /// Takes a student in from another mosque (`user-plus`).
  static const IconData receive = IconData(0xe4d0, fontFamily: _family);
}
