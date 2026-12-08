import 'package:flutter/material.dart';

import '../domain/planning.dart';

extension ActivityVisuals on Activity {
  IconData get icon => switch (this) {
    Activity.walking => Icons.directions_walk_rounded,
    Activity.cycling => Icons.directions_bike_rounded,
    Activity.picnic => Icons.park_outlined,
    Activity.running => Icons.directions_run_rounded,
    Activity.hiking => Icons.hiking_rounded,
    Activity.football => Icons.sports_soccer_rounded,
    Activity.basketball => Icons.sports_basketball_outlined,
    Activity.tennis => Icons.sports_tennis_rounded,
    Activity.volleyball => Icons.sports_volleyball_outlined,
  };
}
