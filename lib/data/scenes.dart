import 'scenes_gecit.dart';
import 'scenes_kavsak.dart';
import 'scenes_model.dart';
import 'scenes_yol.dart';

export 'scenes_model.dart';

/// Bütün sahneler. Soru dosyalarında `scene: kimlik` ile çağrılır.
const scenes = <String, RoadScene>{
  'sagdan': RoadScene(actors: [
    Actor('Kırmızı', kirmizi, Arm.east),
    Actor('Mavi', mavi, Arm.south),
  ]),
  'anayol': RoadScene(actors: [
    Actor('Mavi', mavi, Arm.south),
    Actor('Kırmızı', kirmizi, Arm.east),
  ], signs: {Arm.south: ArmSign.priority, Arm.east: ArmSign.yield}),
  'soladonus': RoadScene(actors: [
    Actor('Kırmızı', kirmizi, Arm.north),
    Actor('Mavi', mavi, Arm.south, turn: Turn.left),
  ]),
  'ambulans': RoadScene(actors: [
    Actor('Ambulans', beyaz, Arm.west, kind: Kind.ambulance),
    Actor('Mavi', mavi, Arm.south),
  ]),
  'tramvay': RoadScene(rails: true, actors: [
    Actor('Tramvay', sari, Arm.west, kind: Kind.tram),
    Actor('Mavi', mavi, Arm.south),
  ]),
  'donel': RoadScene(roundabout: true, actors: [
    Actor('Kırmızı', kirmizi, Arm.west, inside: true),
    Actor('Mavi', mavi, Arm.south),
  ]),
  'ucarac': RoadScene(actors: [
    Actor('Kırmızı', kirmizi, Arm.east),
    Actor('Mavi', mavi, Arm.south),
    Actor('Yeşil', yesil, Arm.west),
  ]),
  'dur': RoadScene(actors: [
    Actor('Kırmızı', kirmizi, Arm.west),
    Actor('Mavi', mavi, Arm.south),
  ], signs: {Arm.south: ArmSign.stop, Arm.west: ArmSign.priority}),
  'bisiklet': RoadScene(actors: [
    Actor('Mavi', mavi, Arm.south),
    Actor('Bisiklet', yesil, Arm.east, kind: Kind.bicycle),
  ]),
  'yaya': RoadScene(crosswalk: true, actors: [
    Actor('Mavi', mavi, Arm.south),
  ]),
  'itfaiye': RoadScene(actors: [
    Actor('Ambulans', beyaz, Arm.south, kind: Kind.ambulance),
    Actor('İtfaiye', kirmizi, Arm.east, kind: Kind.fire),
  ]),
  'isik': RoadScene(waits: {1}, actors: [
    Actor('Mavi', mavi, Arm.south),
    Actor('Kırmızı', kirmizi, Arm.east),
  ], signs: {Arm.south: ArmSign.green, Arm.east: ArmSign.red}),
  'anayoldonus': RoadScene(actors: [
    Actor('Mavi', mavi, Arm.south),
    Actor('Kırmızı', kirmizi, Arm.north, turn: Turn.left),
    Actor('Yeşil', yesil, Arm.east),
  ], signs: {Arm.south: ArmSign.priority, Arm.north: ArmSign.priority, Arm.east: ArmSign.yield}),
  'karma': RoadScene(rails: true, actors: [
    Actor('Ambulans', beyaz, Arm.north, kind: Kind.ambulance),
    Actor('Tramvay', sari, Arm.west, kind: Kind.tram),
    Actor('Mavi', mavi, Arm.south),
  ]),
  ...kavsakSahneleri,
  ...yolSahneleri,
  ...gecitSahneleri,
};
