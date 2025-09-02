class NEOItem {
  final String id;
  final String name;
  final DateTime? closeApproachDate;
  final bool hazardous;
  final double? velocityKmS;
  final double? missDistanceKm;
  final double? absMagnitudeH;
  final double? estDiameterMinM;
  final double? estDiameterMaxM;

  NEOItem({
    required this.id,
    required this.name,
    this.closeApproachDate,
    required this.hazardous,
    this.velocityKmS,
    this.missDistanceKm,
    this.absMagnitudeH,
    this.estDiameterMinM,
    this.estDiameterMaxM,
  });
}