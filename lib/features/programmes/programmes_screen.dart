import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../events/events_screen.dart';
import '../join/join_tacia_screen.dart';
import '../opportunities/opportunities_screen.dart';

class ProgrammesScreen extends StatelessWidget {
  const ProgrammesScreen({super.key});

  static const List<_ProgrammeArea> _areas = [
    _ProgrammeArea(
      icon: Icons.palette_outlined,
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
    _ProgrammeArea(
      icon: Icons.record_voice_over_outlined,
      title: 'Intellectual Development',
      imageAsset: 'assets/images/tacia/programmes/intellectual_development.jpg',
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
    _ProgrammeArea(
      icon: Icons.sports_basketball_outlined,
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
    _ProgrammeArea(
      icon: Icons.science_outlined,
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
    _ProgrammeArea(
      icon: Icons.school_outlined,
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
    _ProgrammeArea(
      icon: Icons.groups_2_outlined,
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
    _ProgrammeArea(
      icon: Icons.trending_up_outlined,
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
    _ProgrammeArea(
      icon: Icons.volunteer_activism_outlined,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Programmes',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: const Color(0xFF100D19),
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: Brand.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TACIA INITIATIVES',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                SizedBox(height: 11),
                Text(
                  'Discover. Develop. Make an impact.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Explore programmes designed to identify, nurture, promote and develop talents.',
                  style: TextStyle(
                    color: Brand.muted,
                    height: 1.5,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 23),
          const Text(
            'Explore opportunities',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 11),
          _ProgrammeLink(
            icon: Icons.event_available_outlined,
            title: 'Events & Competitions',
            description:
                'Discover upcoming TACIA activities, expos, sports and competitions. Register for published events.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const EventsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _ProgrammeLink(
            icon: Icons.lightbulb_outline,
            title: 'Opportunities',
            description:
                'Explore mentorship, training and development opportunities. Apply and track your response.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const OpportunitiesScreen(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Our programme areas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          const Text(
            'Select any programme to explore its objectives, activities and ways to participate.',
            style: TextStyle(
              color: Brand.muted,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          ..._areas.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _AreaCard(
                area: entry.value,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _ProgrammeDetailScreen(
                      area: entry.value,
                      number: entry.key + 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFF100D19),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Brand.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The African Wave for Talent Expo.',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'A platform to inspire, advocate for and nurture talent across Africa.',
                  style: TextStyle(
                    color: Brand.muted,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgrammeArea {
  const _ProgrammeArea({
    required this.icon,
    required this.title,
    required this.detail,
    required this.overview,
    required this.objectives,
    required this.activities,
    required this.participants,
    this.imageAsset,
  });

  final IconData icon;
  final String? imageAsset;
  final String title;
  final String detail;
  final String overview;
  final List<String> objectives;
  final List<String> activities;
  final String participants;
}

class _ProgrammeDetailScreen extends StatelessWidget {
  const _ProgrammeDetailScreen({
    required this.area,
    required this.number,
  });

  final _ProgrammeArea area;
  final int number;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Programme Details',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 35),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF100D19),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (area.imageAsset != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      area.imageAsset!,
                      width: double.infinity,
                      height: 175,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: 57,
                    height: 57,
                    decoration: BoxDecoration(
                      color: Brand.deepPurple,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      area.icon,
                      color: Brand.purpleBright,
                      size: 30,
                    ),
                  ),
                const SizedBox(height: 17),
                Text(
                  'PROGRAMME  ${number.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  area.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  area.detail,
                  style: const TextStyle(
                    color: Brand.muted,
                    height: 1.6,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          _DetailSection(
            icon: Icons.info_outline,
            title: 'About this programme',
            child: Text(
              area.overview,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 12,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DetailSection(
            icon: Icons.flag_outlined,
            title: 'Programme objectives',
            child: Column(
              children: area.objectives
                  .map((item) => _DetailBullet(text: item))
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          _DetailSection(
            icon: Icons.auto_awesome_outlined,
            title: 'Key activities',
            child: Column(
              children: area.activities
                  .map((item) => _DetailBullet(text: item))
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          _DetailSection(
            icon: Icons.people_outline,
            title: 'Who can participate?',
            child: Text(
              area.participants,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 12,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 19),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF211632),
                  Color(0xFF100D19),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Brand.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BE PART OF THE MOVEMENT',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Your talent deserves a platform.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Apply to participate, mentor, volunteer, partner, sponsor or establish a TACIA Club.',
                  style: TextStyle(
                    color: Brand.muted,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const JoinTaciaScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('GET INVOLVED'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Brand.purpleBright, size: 19),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          child,
        ],
      ),
    );
  }
}

class _DetailBullet extends StatelessWidget {
  const _DetailBullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: Icon(
              Icons.circle,
              size: 7,
              color: Brand.purpleBright,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 12,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgrammeLink extends StatelessWidget {
  const _ProgrammeLink({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Brand.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: Brand.purpleBright, size: 27),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Brand.muted,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios,
                size: 13,
                color: Brand.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AreaCard extends StatelessWidget {
  const _AreaCard({
    required this.area,
    required this.onTap,
  });

  final _ProgrammeArea area;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Brand.border),
          ),
          child: Row(
            children: [
              if (area.imageAsset != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    area.imageAsset!,
                    width: 74,
                    height: 58,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: Brand.deepPurple.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    area.icon,
                    color: Brand.purpleBright,
                    size: 21,
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      area.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      area.detail,
                      style: const TextStyle(
                        color: Brand.muted,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Brand.purpleBright,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
