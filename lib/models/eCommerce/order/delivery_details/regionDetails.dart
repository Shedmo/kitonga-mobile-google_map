class RegionDetails {
  final int regionId;
  final String regionName;

  RegionDetails({
    required this.regionId,
    required this.regionName,
  });

  factory RegionDetails.fromJson(Map<String, dynamic> json) {
    return RegionDetails(
      regionId: json['region_id'],
      regionName: json['region_name'],
    );
  }
}
