// Written by tool/make_icon_font.py. Change the drawings there.
import 'package:flutter/widgets.dart';

/// The Missiora icon family: one grid, one stroke, cut corners and eyelets.
abstract final class MsIcons {
  static const _family = 'MissioraIcons';

  /// Missiora: an M and a worker on a label.
  static const mark = IconData(0xE000, fontFamily: _family);

  /// Missions.
  static const missions = IconData(0xE001, fontFamily: _family);

  /// Map.
  static const map = IconData(0xE002, fontFamily: _family);

  /// Picking list.
  static const shelves = IconData(0xE003, fontFamily: _family, matchTextDirection: true);

  /// Rooms.
  static const door = IconData(0xE004, fontFamily: _family, matchTextDirection: true);

  /// Scan.
  static const scan = IconData(0xE005, fontFamily: _family);

  /// More.
  static const more = IconData(0xE006, fontFamily: _family);

  /// Delivery driver.
  static const driver = IconData(0xE007, fontFamily: _family, matchTextDirection: true);

  /// Order picker.
  static const picker = IconData(0xE008, fontFamily: _family);

  /// Hotel team.
  static const hotel = IconData(0xE009, fontFamily: _family);

  /// Low priority.
  static const priorityLow = IconData(0xE00A, fontFamily: _family);

  /// Normal priority.
  static const priorityNormal = IconData(0xE00B, fontFamily: _family);

  /// High priority.
  static const priorityHigh = IconData(0xE00C, fontFamily: _family);

  /// Urgent.
  static const priorityUrgent = IconData(0xE00D, fontFamily: _family);

  /// To accept.
  static const assigned = IconData(0xE00E, fontFamily: _family);

  /// Accepted.
  static const accepted = IconData(0xE00F, fontFamily: _family);

  /// In progress.
  static const inProgress = IconData(0xE010, fontFamily: _family);

  /// Problem.
  static const issue = IconData(0xE011, fontFamily: _family);

  /// Completed.
  static const completed = IconData(0xE012, fontFamily: _family);

  /// Cancelled.
  static const cancelled = IconData(0xE013, fontFamily: _family);

  /// Given to someone else.
  static const reassigned = IconData(0xE014, fontFamily: _family);

  /// New.
  static const fresh = IconData(0xE015, fontFamily: _family);

  /// Everything is sent.
  static const synced = IconData(0xE016, fontFamily: _family);

  /// Waiting to be sent.
  static const toSend = IconData(0xE017, fontFamily: _family);

  /// Offline.
  static const offline = IconData(0xE018, fontFamily: _family);

  /// Server busy.
  static const busy = IconData(0xE019, fontFamily: _family);

  /// Synchronize.
  static const sync = IconData(0xE01A, fontFamily: _family);

  /// Two versions of one label.
  static const conflict = IconData(0xE01B, fontFamily: _family);

  /// Saved on this phone.
  static const onPhone = IconData(0xE01C, fontFamily: _family);

  /// Kept in the history.
  static const archive = IconData(0xE01D, fontFamily: _family);

  /// Photo.
  static const camera = IconData(0xE01E, fontFamily: _family);

  /// No camera.
  static const cameraOff = IconData(0xE01F, fontFamily: _family);

  /// Signature.
  static const signature = IconData(0xE020, fontFamily: _family);

  /// Proof of execution.
  static const stamp = IconData(0xE021, fontFamily: _family);

  /// Position.
  static const position = IconData(0xE022, fontFamily: _family);

  /// No position.
  static const positionOff = IconData(0xE023, fontFamily: _family);

  /// Address.
  static const place = IconData(0xE024, fontFamily: _family);

  /// Time.
  static const clock = IconData(0xE025, fontFamily: _family);

  /// Late.
  static const late = IconData(0xE026, fontFamily: _family);

  /// Code to scan.
  static const qr = IconData(0xE027, fontFamily: _family);

  /// Light on.
  static const torchOn = IconData(0xE028, fontFamily: _family);

  /// Light off.
  static const torchOff = IconData(0xE029, fontFamily: _family);

  /// Type the code.
  static const keyboard = IconData(0xE02A, fontFamily: _family);

  /// Person.
  static const person = IconData(0xE02B, fontFamily: _family);

  /// Call.
  static const call = IconData(0xE02C, fontFamily: _family);

  /// Directions.
  static const directions = IconData(0xE02D, fontFamily: _family);

  /// Done.
  static const check = IconData(0xE02E, fontFamily: _family);

  /// Close.
  static const close = IconData(0xE02F, fontFamily: _family);

  /// Open.
  static const forward = IconData(0xE030, fontFamily: _family, matchTextDirection: true);

  /// Back.
  static const back = IconData(0xE031, fontFamily: _family, matchTextDirection: true);

  /// Start.
  static const play = IconData(0xE032, fontFamily: _family);

  /// Send.
  static const send = IconData(0xE033, fontFamily: _family, matchTextDirection: true);

  /// Changed.
  static const edit = IconData(0xE034, fontFamily: _family);

  /// Start again.
  static const restart = IconData(0xE035, fontFamily: _family);

  /// History.
  static const history = IconData(0xE036, fontFamily: _family);

  /// Error.
  static const alert = IconData(0xE037, fontFamily: _family);

  /// Information.
  static const info = IconData(0xE038, fontFamily: _family);

  /// Refused.
  static const blocked = IconData(0xE039, fontFamily: _family);

  /// Selected.
  static const selected = IconData(0xE03A, fontFamily: _family);

  /// Not selected.
  static const unselected = IconData(0xE03B, fontFamily: _family);

  /// Locked.
  static const lock = IconData(0xE03C, fontFamily: _family);

  /// Show.
  static const show = IconData(0xE03D, fontFamily: _family);

  /// Hide.
  static const hide = IconData(0xE03E, fontFamily: _family);

  /// Sign out.
  static const signOut = IconData(0xE03F, fontFamily: _family, matchTextDirection: true);

  /// Language.
  static const language = IconData(0xE040, fontFamily: _family);

  /// Colours.
  static const colours = IconData(0xE041, fontFamily: _family);

  /// Light.
  static const light = IconData(0xE042, fontFamily: _family);

  /// Dark.
  static const dark = IconData(0xE043, fontFamily: _family);

  /// Same as the phone.
  static const phone = IconData(0xE044, fontFamily: _family);

  /// Notifications off.
  static const bellOff = IconData(0xE045, fontFamily: _family);

  /// Save the map.
  static const download = IconData(0xE046, fontFamily: _family);

  /// Sending.
  static const upload = IconData(0xE047, fontFamily: _family);

  /// Nothing to do.
  static const pause = IconData(0xE048, fontFamily: _family, matchTextDirection: true);
}
