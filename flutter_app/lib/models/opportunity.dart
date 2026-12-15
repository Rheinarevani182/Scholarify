class Opportunity {
  final int id;
  final bool scholarship;
  final String title,
      subtitle,
      description,
      category,
      level,
      deadline,
      url,
      mode,
      fee,
      prize;
  final int? participantFeeAmount;
  final String? poster, sourceUrl;
  const Opportunity(
      {required this.id,
      required this.scholarship,
      required this.title,
      required this.subtitle,
      required this.description,
      required this.category,
      required this.level,
      required this.deadline,
      required this.url,
      required this.mode,
      required this.fee,
      required this.prize,
      this.poster,
      this.sourceUrl,
      this.participantFeeAmount});
  factory Opportunity.fromJson(Map<String, dynamic> data,
          {bool scholarship = false}) =>
      Opportunity(
        id: (data['id'] as num).toInt(),
        scholarship: scholarship,
        title: (data['title'] ?? '').toString(),
        subtitle: (data[scholarship ? 'provider' : 'organizer_name'] ?? '')
            .toString(),
        description: (data['description'] ?? '').toString(),
        category: (data['category'] ?? 'Beasiswa').toString(),
        level: (data[scholarship ? 'location_type' : 'geographic_level'] ?? '')
            .toString(),
        deadline: (data['deadline'] ?? '').toString(),
        url: (data['registration_url'] ?? '').toString(),
        mode: (data['mode'] ?? '').toString(),
        fee: (data['participation_fee'] ?? 'free').toString(),
        prize: (data[scholarship ? 'benefit' : 'prize'] ?? '').toString(),
        poster: data['poster_url']?.toString(),
        sourceUrl: data['source_url']?.toString(),
        participantFeeAmount: (data['participant_fee_amount'] as num?)?.toInt(),
      );
}
