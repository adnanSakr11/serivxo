import 'package:flutter/material.dart';

/// Crafts shown on the Maintenance card (basic home services).
const List<String> maintenanceCrafts = [
  'Plumber',
  'Electrician',
  'Carpenter',
  'AC Technician',
  'Appliance Repair',
  'Cleaner',
];

/// Crafts shown on the Finishing card.
const List<String> finishingCrafts = [
  'Painter',
  'Tiler',
  'Mason',
  'Gypsum & Decor',
  'Aluminum',
  'Blacksmith',
];

/// timeSlot value of an emergency order (the worker sees it as "ASAP").
const String kAsapSlot = 'ASAP - Emergency';

class EmergencyType {
  final String label;
  final String craft;
  final IconData icon;
  final String tip;
  const EmergencyType(this.label, this.craft, this.icon, this.tip);
}

const List<EmergencyType> emergencyTypes = [
  EmergencyType(
    'Water leak / burst pipe',
    'Plumber',
    Icons.water_drop_outlined,
    'Close the main water valve first.',
  ),
  EmergencyType(
    'Electrical fault / sparks',
    'Electrician',
    Icons.bolt,
    'Switch off the main breaker and do not touch exposed wires.',
  ),
  EmergencyType(
    'Gas smell',
    'Appliance Repair',
    Icons.local_fire_department_outlined,
    'No switches, no flames. Open the windows and leave the area.',
  ),
  EmergencyType(
    'Ceiling / wall crack or collapse',
    'Mason',
    Icons.home_repair_service_outlined,
    'Stay away from the damaged area.',
  ),
  EmergencyType(
    'Locked door / broken lock',
    'Carpenter',
    Icons.lock_outline,
    'Keep everyone out of the room if the door is jammed on a hazard.',
  ),
];