/// DTO konfigurasi publik aplikasi dari `GET /api/v1/settings`.
class AppSettingsModel {
  const AppSettingsModel({
    required this.businessName,
    required this.tagline,
    required this.whatsappDisplay,
    required this.whatsappNumber,
    required this.whatsappUrl,
    required this.operationalTimezone,
    this.description,
    this.logoUrl,
    this.isLogoPlaceholder = true,
    this.instagram,
    this.tiktok,
    this.contactEmail,
    this.contactAddress,
    this.operationalHours,
  });

  final String businessName;
  final String tagline;
  final String? description;
  final String? logoUrl;
  final bool isLogoPlaceholder;
  final String whatsappDisplay;
  final String whatsappNumber;
  final String whatsappUrl;
  final String? instagram;
  final String? tiktok;
  final String? contactEmail;
  final String? contactAddress;
  final String? operationalHours;
  final String operationalTimezone;

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    return AppSettingsModel(
      businessName:
          json['business_name']?.toString() ?? 'WASANA Wedding Organizer',
      tagline:
          json['tagline']?.toString() ??
          'Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami.',
      description: json['description']?.toString(),
      logoUrl: json['logo_url']?.toString(),
      isLogoPlaceholder: json['is_logo_placeholder'] == null
          ? json['logo_url'] == null
          : json['is_logo_placeholder'] == true,
      whatsappDisplay: json['whatsapp_display']?.toString() ?? '0858 6975 7356',
      whatsappNumber: json['whatsapp_number']?.toString() ?? '6285869757356',
      whatsappUrl:
          json['whatsapp_url']?.toString() ?? 'https://wa.me/6285869757356',
      instagram: json['instagram']?.toString(),
      tiktok: json['tiktok']?.toString(),
      contactEmail: json['contact_email']?.toString(),
      contactAddress: json['contact_address']?.toString(),
      operationalHours: json['operational_hours']?.toString(),
      operationalTimezone:
          json['operational_timezone']?.toString() ?? 'Asia/Jakarta',
    );
  }
}
