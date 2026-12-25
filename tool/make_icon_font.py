"""Draws the Missiora icon family and writes it as a font.

    python tool/make_icon_font.py        (needs fonttools, shapely and Pillow)

Writes assets/fonts/MissioraIcons.ttf, lib/core/theme/ms_icons.dart and the
contact sheet docs/design/icons.png.

One set of rules for every drawing:
  * a 24 x 24 grid with 2 units of margin
  * strokes of 2.2 units, cut square, with sharp joins
  * straight lines at 0, 45 and 90 degrees; corners are cut, never rounded
  * the only circles are eyelets
  * the state of a mission is told by an upright luggage label: an outline
    while there is work left, a solid shape once it needs no more work or
    needs attention now
"""
import pathlib
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from PIL import Image, ImageDraw, ImageFont
from shapely.geometry import LineString, LinearRing, Point, Polygon
from shapely.geometry.polygon import orient
from shapely.ops import unary_union

ROOT = pathlib.Path(__file__).resolve().parent.parent
W = 2.2


def s(*pts, w=W):
    """An open stroke."""
    return LineString(pts).buffer(w / 2, cap_style='flat', join_style='mitre', mitre_limit=4)


def o(*pts, w=W):
    """A closed outline."""
    return LinearRing(pts).buffer(w / 2, join_style='mitre', mitre_limit=4)


def f(*pts):
    return Polygon(pts)


def fat(*pts, by=W / 2):
    """A solid shape with the same outer edge as the outline through [pts]."""
    return Polygon(pts).buffer(by, join_style='mitre', mitre_limit=4)


def dot(x, y, r=1.35):
    return Point(x, y).buffer(r, 24)


def ring(x, y, r, w=W):
    return Point(x, y).buffer(r + w / 2, 32).difference(Point(x, y).buffer(r - w / 2, 32))


def u(*shapes):
    return unary_union(shapes)


def box(x0, y0, x1, y1, cut=0.0):
    k = cut
    if not k:
        return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
    return [(x0 + k, y0), (x1 - k, y0), (x1, y0 + k), (x1, y1 - k),
            (x1 - k, y1), (x0 + k, y1), (x0, y1 - k), (x0, y0 + k)]


def struck(shape):
    """Crossed out, with a clear gap beside the bar."""
    gap = s((4.2, 1.6), (23.0, 20.4), w=2.4)
    return u(shape.difference(gap), s((2.6, 3.1), (20.9, 21.4)))


# The upright label ----------------------------------------------------------
TAG = [(8.7, 3.1), (15.3, 3.1), (19.9, 7.7), (19.9, 20.9), (4.1, 20.9), (4.1, 7.7)]
EYE = dot(12, 7.1)


def tag(*inside):
    return u(o(*TAG), EYE, *inside)


def solid(*inside):
    return fat(*TAG).difference(u(dot(12, 7.0, 1.5), *inside))


CHECK = s((7.9, 13.9), (11.0, 17.0), (16.3, 11.7))
BANG = u(s((12, 10.6), (12, 15.6), w=2.6), f(*box(10.7, 17, 13.3, 19.4)))
UP = lambda y: s((8.2, y + 3.8), (12, y), (15.8, y + 3.8))
DOWN = lambda y: s((8.2, y), (12, y + 3.8), (15.8, y))

# A cloud with cut corners ---------------------------------------------------
CLOUD = [(6.2, 19.4), (3.1, 16.3), (3.1, 12.9), (6.4, 9.6), (7.2, 9.6), (7.2, 8.2), (10.8, 4.6),
         (13.8, 4.6), (17.4, 8.2), (17.4, 10.2), (18.4, 10.2), (20.9, 12.7), (20.9, 16.3),
         (17.8, 19.4)]
OCTO = box(3.1, 3.1, 20.9, 20.9, 5.2)
CLOCK = s((12, 7), (12, 12.6), (16, 12.6))
PIN = [(9.0, 3.1), (15.0, 3.1), (19.4, 7.5), (19.4, 12.0), (12, 19.4), (4.6, 12.0), (4.6, 7.5)]
CAMERA = u(o((3.1, 6.6), (7.0, 6.6), (9.0, 4.1), (15.0, 4.1), (17.0, 6.6), (20.9, 6.6),
             (20.9, 19.9), (3.1, 19.9)), o(*box(8.2, 9.2, 15.8, 16.8, 2.4)))
BELL = u(o((9, 3.4), (15, 3.4), (18, 6.4), (18, 14), (20.6, 17.4), (3.4, 17.4), (6, 14), (6, 6.4)),
         s((9, 20.6), (15, 20.6)))
AIM = u(o(*box(5.6, 5.6, 18.4, 18.4, 3.8)), dot(12, 12, 2.4), s((12, 1.4), (12, 5.6)),
        s((12, 18.4), (12, 22.6)), s((1.4, 12), (5.6, 12)), s((18.4, 12), (22.6, 12)))
EYEBALL = u(o((2.6, 12), (8.6, 6), (15.4, 6), (21.4, 12), (15.4, 18), (8.6, 18)), dot(12, 12, 2.6))
TORCH = u(o((6.6, 8.6), (17.4, 8.6), (17.4, 11), (15, 13.4), (15, 21), (9, 21), (9, 13.4), (6.6, 11)))
LOOP = u(s((19.4, 9.2), (19.4, 8.3), (15.2, 4.1), (8.8, 4.1), (4.6, 8.3), (4.6, 11.4)),
         f((20.5 + 1.9, 8.2), (19.4, 12.4), (16.4, 8.2)),
         s((4.6, 14.8), (4.6, 15.7), (8.8, 19.9), (15.2, 19.9), (19.4, 15.7), (19.4, 12.8)),
         f((1.6, 15.8), (4.6, 11.6), (7.6, 15.8)))

# name: (shape, mirrored in Arabic, meaning)
ICONS = {
    # The app and its four areas
    'mark': (fat(*TAG).difference(u(dot(12, 7.0, 1.6), s((7.6, 20.4), (7.6, 11.0), (12, 15.4), (16.4, 11.0), (16.4, 20.4), w=2.7))), False, 'Missiora: an M and a worker on a label'),
    'missions': (u(o((10.7, 5.6), (16.6, 5.6), (20.9, 9.9), (20.9, 20.9), (6.4, 20.9), (6.4, 9.9)), dot(13.65, 9.6, 1.25), s((9.6, 13.4), (17.7, 13.4)), s((9.6, 17.1), (15, 17.1)), s((3.1, 17.4), (3.1, 8.0), (8.0, 3.1), (13.2, 3.1))), False, 'Missions'),
    'map': (u(fat(*PIN).difference(dot(12, 9.6, 2.5)), s((5.4, 16.6), (3.2, 20.9), (20.8, 20.9), (18.6, 16.6))), False, 'Map'),
    'shelves': (u(s((3.1, 2), (3.1, 22)), s((20.9, 2), (20.9, 22)), s((3.1, 11.2), (20.9, 11.2)), s((3.1, 19.9), (20.9, 19.9)), f(*box(6, 5.4, 11.2, 10.1)), f(*box(13.2, 14, 18.4, 18.8)), f(*box(6.6, 15.4, 11.2, 18.8))), True, 'Picking list'),
    'door': (u(s((6.1, 21), (6.1, 6.1), (9.1, 3.1), (17.9, 3.1), (17.9, 21)), s((2.4, 20.9), (21.6, 20.9)), dot(14.2, 12.4, 1.5)), True, 'Rooms'),
    'scan': (u(s((3.1, 8.6), (3.1, 6.2), (6.2, 3.1), (8.6, 3.1)), s((15.4, 3.1), (17.8, 3.1), (20.9, 6.2), (20.9, 8.6)), s((20.9, 15.4), (20.9, 17.8), (17.8, 20.9), (15.4, 20.9)), s((8.6, 20.9), (6.2, 20.9), (3.1, 17.8), (3.1, 15.4)), f((10.3, 6.4), (13.7, 6.4), (16.6, 9.3), (16.6, 17.6), (7.4, 17.6), (7.4, 9.3)).difference(dot(12, 9.6, 1.3))), False, 'Scan'),
    'more': (u(s((7.4, 5.2), (16.6, 5.2), w=2.4), s((3, 12), (21, 12), w=2.4), s((3, 18.8), (21, 18.8), w=2.4)), False, 'More'),
    # Roles
    'driver': (u(o((2.6, 5.6), (13.6, 5.6), (13.6, 16.8), (2.6, 16.8)), o((13.6, 9.2), (17.8, 9.2), (21.4, 12.8), (21.4, 16.8), (13.6, 16.8))).difference(u(dot(7.2, 17.6, 3.7), dot(17.2, 17.6, 3.7))).union(u(dot(7.2, 17.6, 2.5), dot(17.2, 17.6, 2.5))), True, 'Delivery driver'),
    'picker': (u(o((6.6, 3.1), (17.4, 3.1), (20.9, 8.2), (20.9, 20.9), (3.1, 20.9), (3.1, 8.2)), s((3.1, 8.9), (20.9, 8.9)), f(*box(9.6, 8.9, 14.4, 14.6))), False, 'Order picker'),
    'hotel': (u(fat((8.8, 8.2), (15.2, 8.2), (20.2, 13.2), (20.2, 15.6), (3.8, 15.6), (3.8, 13.2), by=0.9), s((2, 19.9), (22, 19.9)), s((12, 8), (12, 4)), s((9, 4.1), (15, 4.1))), False, 'Hotel team'),
    # Priorities: the label itself fills up as the matter gets pressing
    'priorityLow': (tag(DOWN(12.6)), False, 'Low priority'),
    'priorityNormal': (tag(s((8, 14.7), (16, 14.7))), False, 'Normal priority'),
    'priorityHigh': (tag(UP(12.6)), False, 'High priority'),
    'priorityUrgent': (solid(UP(10.6), UP(15.0)), False, 'Urgent'),
    # States of a mission
    'assigned': (tag(s((12, 10.4), (12, 16.6)), s((8.2, 13.6), (12, 17.4), (15.8, 13.6))), False, 'To accept'),
    'accepted': (tag(CHECK), False, 'Accepted'),
    'inProgress': (tag(f((9.2, 10.4), (16.4, 14.7), (9.2, 19.0))), False, 'In progress'),
    'issue': (solid(BANG), False, 'Problem'),
    'completed': (solid(CHECK), False, 'Completed'),
    'cancelled': (tag(s((8.6, 11.2), (15.4, 18.0)), s((15.4, 11.2), (8.6, 18.0))), False, 'Cancelled'),
    'reassigned': (tag(s((7.4, 12.6), (14.4, 12.6), w=1.9), f((13.4, 9.9), (17.2, 12.6), (13.4, 15.0)), s((16.6, 16.9), (9.6, 16.9), w=1.9), f((10.6, 14.6), (6.8, 16.9), (10.6, 19.4))), False, 'Given to someone else'),
    'fresh': (tag(s((12, 10.6), (12, 18.8)), s((7.9, 14.7), (16.1, 14.7))), False, 'New'),
    # Exchange with the dispatcher
    'synced': (u(o(*CLOUD), s((7.9, 13.0), (10.9, 16.0), (15.9, 11.0))), False, 'Everything is sent'),
    'toSend': (u(o(*CLOUD), s((12, 16.9), (12, 11)), s((8.6, 13.2), (12, 9.8), (15.4, 13.2))), False, 'Waiting to be sent'),
    'offline': (struck(o(*CLOUD)), False, 'Offline'),
    'busy': (u(o(*CLOUD), s((9.9, 10.6), (9.9, 16.6)), s((14.1, 10.6), (14.1, 16.6))), False, 'Server busy'),
    'sync': (LOOP, False, 'Synchronize'),
    'conflict': (u(f((8.2, 2.2), (10.4, 2.2), (7.6, 7.4), (11.2, 12.2), (7.6, 17.0), (9.2, 19.6), (2.0, 19.6), (2.0, 8.4)), o((13.4, 5.1), (16.2, 5.1), (20.9, 9.8), (20.9, 20.9), (13.6, 20.9), (11.9, 17.9), (15.6, 12.9), (12.0, 8.1), w=2.1)), False, 'Two versions of one label'),
    'onPhone': (u(o(*box(5.6, 3.1, 18.4, 20.9, 2)), s((8.6, 11.8), (11.2, 14.4), (15.6, 10.0)), s((10, 18.0), (14, 18.0), w=1.6)), False, 'Saved on this phone'),
    'archive': (u(o((3.1, 3.6), (20.9, 3.6), (20.9, 8.6), (3.1, 8.6)), s((5, 8.6), (5, 20.4), (19, 20.4), (19, 8.6)), s((9, 13.2), (15, 13.2))), False, 'Kept in the history'),
    # Proof of execution
    'camera': (CAMERA, False, 'Photo'),
    'cameraOff': (struck(CAMERA), False, 'No camera'),
    'signature': (u(s((3, 20.9), (21, 20.9)), o((5.0, 13.4), (15.0, 3.4), (18.6, 7.0), (8.6, 17.0), (5.0, 17.0)), s((12.4, 6), (16, 9.6), w=1.8)), False, 'Signature'),
    'stamp': (u(s((3, 20.9), (21, 20.9)), fat((4.6, 13.6), (19.4, 13.6), (19.4, 16.6), (4.6, 16.6), by=0.9), f((10.2, 13), (10.2, 9.6), (7.6, 7), (7.6, 4.6), (10, 2.2), (14, 2.2), (16.4, 4.6), (16.4, 7), (13.8, 9.6), (13.8, 13))), False, 'Proof of execution'),
    'position': (AIM, False, 'Position'),
    'positionOff': (struck(AIM), False, 'No position'),
    'place': (u(o(*PIN), dot(12, 9.6, 2.3), s((8.4, 21.4), (15.6, 21.4), w=1.6)), False, 'Address'),
    'clock': (u(o(*OCTO), CLOCK), False, 'Time'),
    'late': (u(fat(*OCTO).difference(CLOCK)), False, 'Late'),
    'qr': (u(o(*box(3.1, 3.1, 9.3, 9.3)), o(*box(14.7, 3.1, 20.9, 9.3)), o(*box(3.1, 14.7, 9.3, 20.9)), f(*box(13.4, 13.4, 17, 17)), f(*box(18.4, 13.4, 22, 15.6)), f(*box(18.4, 18.4, 22, 22)), f(*box(13.4, 19.2, 16.4, 22))), False, 'Code to scan'),
    'torchOn': (u(TORCH, s((12, 5.9), (12, 1.8)), s((7.2, 5.6), (4.6, 3.0)), s((16.8, 5.6), (19.4, 3.0))), False, 'Light on'),
    'torchOff': (struck(TORCH), False, 'Light off'),
    'keyboard': (u(o(*box(2.6, 5.6, 21.4, 18.4, 2)), *[f(*box(x, 8.8, x + 2, 10.8)) for x in (6, 9.33, 12.66, 16)], s((7.6, 14.6), (16.4, 14.6))), False, 'Type the code'),
    # Contact and movement
    'person': (u(o(*box(8, 3.1, 16, 11.1, 2.4)), s((3.6, 21.6), (3.6, 18.2), (7.0, 14.8), (17.0, 14.8), (20.4, 18.2), (20.4, 21.6))), False, 'Person'),
    'call': (o((4.1, 3.1), (8.4, 3.1), (10.6, 8.2), (8.2, 10.2), (13.8, 15.8), (15.8, 13.4), (20.9, 15.6), (20.9, 19.9), (19.9, 20.9), (15.6, 20.0), (4.0, 8.4), (3.1, 4.1)), False, 'Call'),
    'directions': (u(o((12, 2.2), (21.8, 12), (12, 21.8), (2.2, 12)), s((9, 16), (9, 11.6), (13, 11.6)), f((12.6, 8.2), (16.4, 11.6), (12.6, 15))), False, 'Directions'),
    # General
    'check': (s((3.6, 12.4), (9.4, 18.2), (20.4, 7.2), w=2.8), False, 'Done'),
    'close': (u(s((5, 5), (19, 19), w=2.6), s((19, 5), (5, 19), w=2.6)), False, 'Close'),
    'forward': (s((8.4, 4.4), (16, 12), (8.4, 19.6), w=2.6), True, 'Open'),
    'back': (u(s((21, 12), (5, 12), w=2.4), s((11.8, 4.2), (4, 12), (11.8, 19.8), w=2.4)), True, 'Back'),
    'play': (f((6, 2.6), (20.4, 12), (6, 21.4)), False, 'Start'),
    'send': (u(o((3.1, 4.2), (20.4, 12), (3.1, 19.8), (6.4, 12)), s((6.4, 12), (13, 12))), True, 'Send'),
    'edit': (u(o((4.1, 15.8), (15.8, 4.1), (19.9, 8.2), (8.2, 19.9), (4.1, 19.9)), s((12.4, 7.4), (16.6, 11.6))), False, 'Changed'),
    'restart': (u(s((6.2, 6.6), (8.7, 4.1), (15.3, 4.1), (19.9, 8.7), (19.9, 15.3), (15.3, 19.9), (8.7, 19.9), (4.1, 15.3), (4.1, 12.6)), f((3.2, 2.6), (10.6, 8.0), (3.2, 10.4))), False, 'Start again'),
    'history': (u(s((4.1, 12), (4.1, 15.3), (8.7, 19.9), (15.3, 19.9), (19.9, 15.3), (19.9, 8.7), (15.3, 4.1), (8.7, 4.1), (6.2, 6.6)), f((3.2, 2.6), (10.6, 8.0), (3.2, 10.4)), s((12, 7.6), (12, 12.8), (15.6, 12.8), w=1.9)), False, 'History'),
    'alert': (fat(*OCTO).difference(u(s((12, 6.2), (12, 13.6), w=2.6), f(*box(10.7, 15.4, 13.3, 18)))), False, 'Error'),
    'info': (u(o(*OCTO), s((12, 10.6), (12, 17.6), w=2.4), f(*box(10.8, 6.2, 13.2, 8.6))), False, 'Information'),
    'blocked': (u(o(*OCTO), s((7, 12), (17, 12), w=2.6)), False, 'Refused'),
    'selected': (fat(*OCTO).difference(s((7.0, 12.2), (10.8, 16.0), (17.2, 9.6), w=2.5)), False, 'Selected'),
    'unselected': (o(*OCTO), False, 'Not selected'),
    'lock': (u(o((3.9, 10.2), (20.1, 10.2), (20.1, 20.9), (3.9, 20.9)), s((7.4, 10), (7.4, 6.2), (10.5, 3.1), (13.5, 3.1), (16.6, 6.2), (16.6, 10)), dot(12, 15.5, 1.7)), False, 'Locked'),
    'show': (EYEBALL, False, 'Show'),
    'hide': (struck(EYEBALL), False, 'Hide'),
    'signOut': (u(s((13, 3.1), (6.2, 3.1), (3.1, 6.2), (3.1, 17.8), (6.2, 20.9), (13, 20.9)), s((8.6, 12), (19.4, 12)), s((15.4, 6.6), (20.8, 12), (15.4, 17.4))), True, 'Sign out'),
    'language': (u(o(*OCTO), o(*box(8.2, 3.1, 15.8, 20.9, 3.4), w=1.9), s((3.4, 12), (20.6, 12), w=1.9)), False, 'Language'),
    'colours': (u(o((3.1, 6.2), (6.2, 3.1), (10.6, 3.1), (10.6, 20.9), (3.1, 20.9)), f((13, 9.0), (17.3, 4.7), (22.2, 9.6), (13, 18.8)), f((13.6, 21.9), (22, 13.5), (22, 21.9)), dot(6.85, 16.9, 1.35)), False, 'Colours'),
    'light': (u(fat(*box(8.6, 8.6, 15.4, 15.4, 2)), *[s(a, b) for a, b in [((12, 1.6), (12, 5)), ((12, 19), (12, 22.4)), ((1.6, 12), (5, 12)), ((19, 12), (22.4, 12)), ((4.6, 4.6), (7, 7)), ((17, 17), (19.4, 19.4)), ((19.4, 4.6), (17, 7)), ((7, 17), (4.6, 19.4))]]), False, 'Light'),
    'dark': (o((9.6, 3.6), (8.4, 6.8), (8.4, 10.4), (13.6, 15.6), (17.2, 15.6), (20.4, 14.4), (18.6, 17.8), (15.3, 20.9), (8.7, 20.9), (3.1, 15.3), (3.1, 8.7), (6.2, 5.4)), False, 'Dark'),
    'phone': (u(o(*box(5.6, 3.1, 18.4, 20.9, 2)), s((9.6, 17.4), (14.4, 17.4), w=2)), False, 'Same as the phone'),
    'bellOff': (struck(BELL), False, 'Notifications off'),
    'download': (u(s((12, 2.4), (12, 13.6)), s((6.4, 8.6), (12, 14.2), (17.6, 8.6)), s((3.1, 14.8), (3.1, 20.9), (20.9, 20.9), (20.9, 14.8))), False, 'Save the map'),
    'upload': (u(s((12, 16), (12, 4.6)), s((6.4, 9.4), (12, 3.8), (17.6, 9.4)), s((3.1, 14.8), (3.1, 20.9), (20.9, 20.9), (20.9, 14.8))), False, 'Sending'),
    'pause': (u(o((3.6, 8.6), (16.9, 8.6), (16.9, 17), (13.2, 20.7), (7.3, 20.7), (3.6, 17)), s((16.9, 11), (20.9, 11), (20.9, 15), (17.6, 15)), s((7.4, 2), (7.4, 5.8)), s((12.6, 2), (12.6, 5.8))), True, 'Nothing to do'),
}

SCALE, UPEM = 100, 2400


def rings(shape):
    for poly in getattr(shape, 'geoms', [shape]):
        if poly.geom_type != 'Polygon' or poly.area < 0.02:
            continue
        poly = orient(poly.simplify(0.004), 1)
        yield poly.exterior.coords[:-1]
        for hole in poly.interiors:
            yield hole.coords[:-1]


def glyph(shape):
    pen = TTGlyphPen(None)
    for ring_ in rings(shape):
        # The baseline is the bottom of the grid and y points up.
        pts = [(round(x * SCALE), round((24 - y) * SCALE)) for x, y in ring_]
        pen.moveTo(pts[0])
        for p in pts[1:]:
            pen.lineTo(p)
        pen.closePath()
    return pen.glyph()


def svg_path(shape, k=1.0, dx=0.0, dy=0.0):
    return ' '.join('M' + ' L'.join(f'{x * k + dx:.2f},{y * k + dy:.2f}' for x, y in r) + ' Z'
                    for r in rings(shape))


def main():
    names = ['.notdef', *ICONS]
    fb = FontBuilder(UPEM, isTTF=True)
    fb.setupGlyphOrder(names)
    fb.setupCharacterMap({0xE000 + i: n for i, n in enumerate(ICONS)})
    fb.setupGlyf({'.notdef': TTGlyphPen(None).glyph(), **{n: glyph(v[0]) for n, v in ICONS.items()}})
    table = fb.font['glyf']
    fb.setupHorizontalMetrics({n: (UPEM, getattr(table[n], 'xMin', 0) or 0) for n in names})
    fb.setupHorizontalHeader(ascent=UPEM, descent=0)
    fb.setupNameTable({'familyName': 'MissioraIcons', 'styleName': 'Regular'})
    fb.setupOS2(sTypoAscender=UPEM, sTypoDescender=0, usWinAscent=UPEM, usWinDescent=0)
    fb.setupPost()
    font = ROOT / 'assets/fonts/MissioraIcons.ttf'
    fb.save(font)

    lines = ['// Written by tool/make_icon_font.py. Change the drawings there.',
             "import 'package:flutter/widgets.dart';", '',
             '/// The Missiora icon family: one grid, one stroke, cut corners and eyelets.',
             'abstract final class MsIcons {', "  static const _family = 'MissioraIcons';", '']
    for i, (n, (_, mirrored, what)) in enumerate(ICONS.items()):
        extra = ', matchTextDirection: true' if mirrored else ''
        lines += [f'  /// {what}.', f'  static const {n} = IconData(0x{0xE000 + i:X}, fontFamily: _family{extra});']
    (ROOT / 'lib/core/theme/ms_icons.dart').write_text('\n'.join(lines + ['}', '']), encoding='utf8', newline='\n')
    sheet(font)
    print(len(ICONS), 'icons', font.stat().st_size, 'bytes')


def sheet(font):
    cols, cw, ch = 9, 176, 168
    rows = -(-len(ICONS) // cols)
    im = Image.new('RGB', (cols * cw, rows * ch), (238, 243, 243))
    d = ImageDraw.Draw(im)
    big, small = ImageFont.truetype(str(font), 72), ImageFont.truetype(str(font), 24)
    text = ImageFont.truetype(str(ROOT / 'assets/fonts/ReadexPro_500Medium.ttf'), 14)
    for i, n in enumerate(ICONS):
        x, y = i % cols * cw, i // cols * ch
        d.text((x + 26, y + 26), chr(0xE000 + i), font=big, fill=(8, 38, 40))
        d.text((x + 122, y + 74), chr(0xE000 + i), font=small, fill=(11, 79, 82))
        d.text((x + 26, y + 112), n, font=text, fill=(50, 80, 82))
    out = ROOT / 'docs/design/icons.png'
    out.parent.mkdir(parents=True, exist_ok=True)
    im.save(out, optimize=True)


if __name__ == '__main__':
    main()
