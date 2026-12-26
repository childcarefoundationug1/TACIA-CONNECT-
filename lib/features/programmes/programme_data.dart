import 'package:flutter/material.dart';

class ProgrammeArea {
  const ProgrammeArea({
    required this.id,
    required this.iconKey,
    required this.title,
    required this.detail,
    required this.overview,
    required this.objectives,
    required this.activities,
    required this.participants,
    this.imageAsset,
    this.status = 'published',
    this.sortOrder = 0,
  });

  final String id;
  final String iconKey;
  final String? imageAsset;
  final String title;
  final String detail;
  final String overview;
  final List<String> objectives;
  final List<String> activities;
  final String participants;
  final String status;
  final int sortOrder;

  IconData get icon => programmeIcon(iconKey);

  bool get isPublished => status == 'published';

  ProgrammeArea copyWith({
    String? title,
    String? detail,
    String? overview,
    List<String>? objectives,
    List<String>? activities,
    String? participants,
    String? status,
  }) {
    return ProgrammeArea(
      id: id,
      iconKey: iconKey,
      imageAsset: imageAsset,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      overview: overview ?? this.overview,
      objectives: objectives ?? this.objectives,
      activities: activities ?? this.activities,
      participants: participants ?? this.participants,
      status: status ?? this.status,
      sortOrder: sortOrder,
    );
  }

  Map<String, dynamic> toMap() => {
        'iconKey': iconKey,
        'imageAsset': imageAsset,
        'title': title,
        'detail': detail,
        'overview': overview,
        'objectives': objectives,
        'activities': activities,
        'participants': participants,
        'status': status,
        'sortOrder': sortOrder,
      };

  factory ProgrammeArea.fromMap(
    String id,
    Map<String, dynamic> data, {
    ProgrammeArea? fallback,
  }) {
    final original = fallback ?? programmeDefaults.firstWhere(
      (item) => item.id == id,
      orElse: () => programmeDefaults.first,
    );

    List<String> readList(String key, List<String> defaultValue) {
      final value = data[key];
      if (value is! List) return defaultValue;
      return value.whereType<String>().toList();
    }

    return ProgrammeArea(
      id: id,
      iconKey: data['iconKey'] is String
          ? data['iconKey'] as String
          : original.iconKey,
      imageAsset: data['imageAsset'] is String
          ? data['imageAsset'] as String
          : original.imageAsset,
      title: data['title'] is String
          ? data['title'] as String
          : original.title,
      detail: data['detail'] is String
          ? data['detail'] as String
          : original.detail,
      overview: data['overview'] is String
          ? data['overview'] as String
          : original.overview,
      objectives: readList('objectives', original.objectives),
      activities: readList('activities', original.activities),
      participants: data['participants'] is String
          ? data['participants'] as String
          : original.participants,
      status: data['status'] is String
          ? data['status'] as String
          : original.status,
      sortOrder: data['sortOrder'] is int
          ? data['sortOrder'] as int
          : original.sortOrder,
    );
  }
}

IconData programmeIcon(String key) {
  switch (key) {
    case 'record_voice_over':
      return Icons.record_voice_over_outlined;
    case 'sports_basketball':
      return Icons.sports_basketball_outlined;
    case 'science':
      return Icons.science_outlined;
    case 'school':
      return Icons.school_outlined;
    case 'groups':
      return Icons.groups_2_outlined;
    case 'trending_up':
      return Icons.trending_up_outlined;
    case 'volunteer_activism':
      return Icons.volunteer_activism_outlined;
    case 'palette':
    default:
      return Icons.palette_outlined;
  }
}

const List<ProgrammeArea> programmeDefaults = [
  ProgrammeArea(
    id: 'creative_arts',
    iconKey: 'palette',
    sortOrder: 1,
    title: 'Creative Arts',
    detail: 'Music, dance, drama, stage performance and creative writing.',
    overview:
        'A platform for discovering, nurturing and promoting creative expression. TACIA recognises the power of artistic talent to inspire, communicate ideas and create opportunities.',
    objectives: [
      'Identify and encourage emerging creative talents.',
      'Develop artistic skills through training and practical exposure.',
      'Provide opportunities for creative expression and presentation.',
      'Promote creativity as a tool for personal and community development.',
    ],
    activities: [
      'Music and singing activities.',
      'Dance training and performances.',
      'Drama and stage comedy.',
      'Creative writing and literary activities.',
      'Talent exhibitions and competitions.',
    ],
    participants:
        'Aspiring and established musicians, dancers, actors, performers, writers, creative groups and anyone interested in developing artistic abilities.',
  ),
  ProgrammeArea(
    id: 'intellectual_development',
    iconKey: 'record_voice_over',
    sortOrder: 2,
    imageAsset: 'assets/images/tacia/programmes/intellectual_development.jpg',
    title: 'Intellectual Development',
    detail: 'Debates, essay writing, public speaking and intellectual competitions.',
    overview:
        'A programme that encourages critical thinking, communication, confidence and the exchange of ideas. It creates opportunities for young people to demonstrate and develop their intellectual abilities.',
    objectives: [
      'Strengthen critical thinking and problem-solving abilities.',
      'Develop public speaking and communication skills.',
      'Encourage reading, research, writing and informed discussion.',
      'Create platforms for intellectual exchange and healthy competition.',
    ],
    activities: [
      'Debate competitions.',
      'Essay and creative writing competitions.',
      'Public speaking events.',
      'Intellectual discussions and talent talks.',
      'Educational exhibitions and presentations.',
    ],
    participants:
        'Students, young professionals, writers, speakers, debaters, researchers and individuals interested in learning and intellectual growth.',
  ),
  ProgrammeArea(
    id: 'sports',
    iconKey: 'sports_basketball',
    sortOrder: 3,
    title: 'Sports',
    detail: 'Football, basketball, volleyball, chess and athletics.',
    overview:
        'A programme that uses sports to identify talent, encourage discipline, promote teamwork and create opportunities for young people to demonstrate their sporting abilities.',
    objectives: [
      'Identify and nurture sporting abilities.',
      'Promote teamwork, discipline and sportsmanship.',
      'Encourage active participation and healthy competition.',
      'Create opportunities for sporting talent to be showcased.',
    ],
    activities: [
      'Football tournaments.',
      'Basketball competitions.',
      'Volleyball tournaments.',
      'Chess competitions.',
      'Athletics and other sporting activities.',
    ],
    participants:
        'Young athletes, sports enthusiasts, school teams, community teams, sports clubs, coaches and people interested in supporting sporting talent.',
  ),
  ProgrammeArea(
    id: 'science_innovation',
    iconKey: 'science',
    sortOrder: 4,
    title: 'Science & Innovation',
    detail: 'Scientific exhibitions, creative ideas and innovation competitions.',
    overview:
        'A programme that encourages curiosity, research, experimentation and innovative thinking. It gives young people opportunities to explore ideas and demonstrate creative solutions.',
    objectives: [
      'Encourage scientific curiosity and practical learning.',
      'Promote research, creativity and innovation.',
      'Provide platforms to showcase ideas and inventions.',
      'Encourage problem-solving through scientific thinking.',
    ],
    activities: [
      'Scientific exhibitions.',
      'Science and innovation competitions.',
      'Project presentations and demonstrations.',
      'Creative idea showcases.',
      'Learning and knowledge-sharing sessions.',
    ],
    participants:
        'Students, young innovators, researchers, science enthusiasts, inventors, educators and individuals with ideas they want to develop.',
  ),
  ProgrammeArea(
    id: 'mentorship_guidance',
    iconKey: 'school',
    sortOrder: 5,
    title: 'Mentorship & Guidance',
    detail: 'Career guidance, mentorship and psychosocial support.',
    overview:
        'A programme designed to support personal growth through mentorship, career guidance and psychosocial support. It connects emerging talents with guidance that can help them make informed decisions and develop their potential.',
    objectives: [
      'Provide career guidance and direction.',
      'Connect emerging talents with experienced mentors.',
      'Support personal development and confidence.',
      'Promote access to appropriate psychosocial support.',
    ],
    activities: [
      'Mentorship sessions.',
      'Career guidance activities.',
      'Talent talks and experience-sharing sessions.',
      'Personal development discussions.',
      'Psychosocial support initiatives.',
    ],
    participants:
        'Young people seeking guidance, emerging talents, experienced professionals, educators and individuals willing to mentor or support others.',
  ),
  ProgrammeArea(
    id: 'capacity_building',
    iconKey: 'groups',
    sortOrder: 6,
    title: 'Capacity Building',
    detail: 'Workshops, seminars, conferences, talent talks and camps.',
    overview:
        'A programme focused on strengthening knowledge, skills and confidence through learning experiences, practical training and interaction with people who have relevant expertise.',
    objectives: [
      'Improve practical and professional skills.',
      'Build confidence and leadership abilities.',
      'Encourage continuous learning and knowledge exchange.',
      'Strengthen the capacity of individuals and talent groups.',
    ],
    activities: [
      'Workshops and training sessions.',
      'Seminars and conferences.',
      'Talent talk shows.',
      'Physical and electronic meetings.',
      'Talent development camps.',
    ],
    participants:
        'Students, young people, emerging talents, professionals, educators, institutions, community groups and interested organisations.',
  ),
  ProgrammeArea(
    id: 'talent_development',
    iconKey: 'trending_up',
    sortOrder: 7,
    title: 'Talent Development',
    detail: 'Identifying, nurturing, training and promoting emerging talents.',
    overview:
        'Talent development is central to TACIA’s mission. The programme focuses on recognising individual abilities, supporting their growth and creating opportunities for talents to be developed and showcased.',
    objectives: [
      'Identify talents and abilities across different fields.',
      'Support the growth and development of emerging talents.',
      'Encourage training, practice and continuous improvement.',
      'Promote talent visibility and opportunities for wealth creation.',
    ],
    activities: [
      'Talent identification and assessment activities.',
      'Skills development and talent training.',
      'Mentorship and career guidance.',
      'Talent exhibitions and competitions.',
      'Opportunities to showcase developed abilities.',
    ],
    participants:
        'Emerging and established talents, young people, artists, athletes, innovators, writers, performers and individuals seeking to develop their abilities.',
  ),
  ProgrammeArea(
    id: 'community_development',
    iconKey: 'volunteer_activism',
    sortOrder: 8,
    title: 'Community Development',
    detail: 'Community participation, collaboration and initiatives that create positive social impact.',
    overview:
        'A programme that encourages communities and institutions to participate in identifying, nurturing and promoting talent. It recognises that sustainable talent development benefits from collaboration and shared responsibility.',
    objectives: [
      'Encourage community participation in talent development.',
      'Strengthen collaboration with schools and institutions.',
      'Promote local talent activities and exhibitions.',
      'Encourage partnerships that create positive social impact.',
    ],
    activities: [
      'Community talent initiatives.',
      'TACIA Clubs in schools and institutions.',
      'School and institutional visits.',
      'Termly and semester talent exhibitions.',
      'Collaborative and cross-cultural exchange activities.',
    ],
    participants:
        'Communities, schools, colleges, universities, churches, institutions, community leaders, organisations, volunteers and young people.',
  ),
];
