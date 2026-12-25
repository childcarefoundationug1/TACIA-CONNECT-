import 'package:flutter/material.dart';

import '../../core/brand.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _values = [
    ('Professionalism', Icons.workspace_premium_outlined),
    ('Integrity', Icons.verified_user_outlined),
    ('Teamwork', Icons.groups_outlined),
    ('Creativity and Innovation', Icons.lightbulb_outline_rounded),
    ('Commitment', Icons.handshake_outlined),
  ];

  static const _activities = [
    (
      'Talent competitions',
      'Debates, essay writing, dance, stage comedy performances and public speaking.',
      Icons.emoji_events_outlined,
    ),
    (
      'Sports',
      'Football, basketball, volleyball, chess and athletics.',
      Icons.sports_basketball_outlined,
    ),
    (
      'Science and innovation',
      'Scientific exhibitions and competitions that encourage discovery and inventiveness.',
      Icons.science_outlined,
    ),
    (
      'Career guidance',
      'Guidance that helps young people prepare for future careers and responsibilities.',
      Icons.school_outlined,
    ),
    (
      'Mentorship',
      'Connecting young people with experienced people who can guide and inspire them.',
      Icons.diversity_3_outlined,
    ),
    (
      'Psychosocial support',
      'Support that contributes to the wellbeing and development of young people.',
      Icons.favorite_border_rounded,
    ),
    (
      'Talent training',
      'Practical development in dance, music, writing and other creative disciplines.',
      Icons.auto_awesome_outlined,
    ),
  ];

  static const _roleModels = [
    'Doctors',
    'Teachers',
    'Dancers',
    'Academicians',
    'Financial experts',
    'Lawyers',
    'Artists',
    'Athletes',
    'Economists',
    'Coaches',
    'Scientists',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'About TACIA',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          const _AboutHero(),
          const SizedBox(height: 25),

          const _SectionHeading(
            number: '01',
            title: 'Who we are',
            subtitle: 'The organisation behind the movement.',
          ),
          const _InformationCard(
            child: Text(
              'TACIA stands for TALENTS CALLING IN AFRICA. '
              'TACIA INITIATIVES LIMITED is a company incorporated and '
              'gazetted by the Government of Uganda through the Uganda '
              'Registration Services Bureau (URSB).\n\n'
              'TACIA is an initiative dedicated to identifying, nurturing, '
              'promoting and developing talent among young people across '
              'Africa and beyond.',
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '02',
            title: 'The story behind TACIA',
            subtitle: 'A personal experience that inspired a continental vision.',
          ),
          const _InformationCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '29 JUNE 2021',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'TACIA was born following its founder’s first deployment '
                  'as a Medical Clinical Officer in a rural setting in the '
                  'Teso sub-region of Eastern Uganda.',
                ),
                SizedBox(height: 12),
                Text(
                  'As a fresh medical graduate with strong interests and '
                  'abilities in writing, public speaking and administration, '
                  'the founder experienced the challenge of having natural '
                  'talents but lacking the space and opportunities to develop '
                  'and fully express them.',
                ),
                SizedBox(height: 12),
                Text(
                  'A defining moment came when a 15-year-old boy sent a '
                  'message sharing his dream of becoming a great and '
                  'influential dancer in Uganda. The founder believed in '
                  'the young dancer’s dream, but recognised that there was '
                  'no platform immediately available to provide the support '
                  'he needed.',
                ),
                SizedBox(height: 12),
                Text(
                  'That encounter inspired a bigger question: how could '
                  'many other young people with emerging talents be given '
                  'the space, encouragement, mentorship and opportunities '
                  'to pursue their dreams?',
                ),
                SizedBox(height: 12),
                Text(
                  'This experience gradually developed into the momentum, '
                  'passion and confidence to establish an umbrella dedicated '
                  'to talent exploration and development across Africa. '
                  'That vision became TACIA.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '03',
            title: 'Our vision',
            subtitle: 'The future we are working towards.',
          ),
          const _InformationCard(
            child: Text(
              'To become Africa’s leading creative and innovative talent platform.',
              style: TextStyle(
                color: Brand.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
                height: 1.5,
              ),
            ),
          ),

          const SizedBox(height: 20),
          const _SectionHeading(
            number: '04',
            title: 'Our mission',
            subtitle: 'What we are committed to doing.',
          ),
          const _InformationCard(
            child: Text(
              'To create a platform aiming at identifying, nurturing, '
              'promoting and developing talents among youths across the '
              'African continent and the globe at large.',
            ),
          ),

          const SizedBox(height: 20),
          const _SectionHeading(
            number: '05',
            title: 'Our passion',
            subtitle: 'Why empowering young people matters.',
          ),
          const _InformationCard(
            child: Text(
              'Our greatest passion is empowering youths. We deliberately '
              'encourage young people to explore their talents and recognise '
              'their natural abilities as valuable resources for performance, '
              'productivity and socioeconomic growth.\n\n'
              'We believe the younger generation deserves guidance and '
              'support to realise, reach and maximise its potential.\n\n'
              'We recognise Africa as a reservoir of immense talent waiting '
              'to be discovered and harnessed. Every young person, regardless '
              'of background or circumstance, deserves an opportunity to '
              'discover and cultivate their abilities.',
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '06',
            title: 'Our purpose and objectives',
            subtitle: 'The principles that direct our work.',
          ),
          const _InformationCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OUR MAIN OBJECTIVE',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'To serve a God-given purpose using talents.',
                  style: TextStyle(
                    color: Brand.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'SPECIFIC OBJECTIVES',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 12),
                _NumberedItem(
                  number: '01',
                  text: 'Undertake research on talent development and utilisation among youths.',
                ),
                _NumberedItem(
                  number: '02',
                  text: 'Create a global platform for talent exploration.',
                ),
                _NumberedItem(
                  number: '03',
                  text: 'Empower young people to utilise their talents for wealth creation.',
                ),
                _NumberedItem(
                  number: '04',
                  text: 'Create an African space for mentorship, career guidance and psychosocial support to prepare young people for future roles and responsibilities.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '07',
            title: 'Our core values',
            subtitle: 'The standards that guide our organisation.',
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _values.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.45,
            ),
            itemBuilder: (context, index) {
              final value = _values[index];
              return _ValueCard(
                title: value.$1,
                icon: value.$2,
              );
            },
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '08',
            title: 'Our activities',
            subtitle: 'Spaces where talent is discovered and developed.',
          ),
          ..._activities.map(
            (activity) => _ActivityCard(
              title: activity.$1,
              description: activity.$2,
              icon: activity.$3,
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '09',
            title: 'Inspiration through role models',
            subtitle: 'Learning from people with experience and expertise.',
          ),
          _InformationCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'During its engagements, TACIA draws inspiration from '
                  'role models and professionals whose knowledge, experience '
                  'and achievements can encourage young people to pursue '
                  'their abilities.',
                ),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _roleModels
                      .map((name) => _Tag(label: name))
                      .toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '10',
            title: 'Talent identification and capacity building',
            subtitle: 'Making sure emerging talent is not overlooked.',
          ),
          const _InformationCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TACIA recognises the importance of beginning talent '
                  'identification early so that abilities are not left '
                  'unnoticed or untapped.',
                ),
                SizedBox(height: 12),
                _BulletItem(text: 'Workshops'),
                _BulletItem(text: 'Talent talk shows'),
                _BulletItem(text: 'Seminars'),
                _BulletItem(text: 'Physical and electronic conferences'),
                _BulletItem(text: 'Meetings'),
                _BulletItem(text: 'Camps'),
                SizedBox(height: 12),
                Text(
                  'Through these talent awareness and capacity-building '
                  'programmes, TACIA seeks to instil confidence and direction '
                  'in young people, encouraging them to embrace and pursue '
                  'their talents.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '11',
            title: 'Our practical arms',
            subtitle: 'The three areas through which TACIA advances its work.',
          ),
          const _InformationCard(
            child: Column(
              children: [
                _PillarItem(
                  icon: Icons.school_outlined,
                  title: 'Capacity building',
                  description: 'Equipping young people with knowledge, skills, guidance and confidence.',
                ),
                Divider(color: Brand.border, height: 25),
                _PillarItem(
                  icon: Icons.trending_up_rounded,
                  title: 'Value addition',
                  description: 'Supporting the growth, improvement and meaningful development of talent.',
                ),
                Divider(color: Brand.border, height: 25),
                _PillarItem(
                  icon: Icons.manage_accounts_outlined,
                  title: 'Talent management',
                  description: 'Supporting talent development for individual and community enhancement.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '12',
            title: 'Collaboration and partnerships',
            subtitle: 'Building networks that create opportunities.',
          ),
          const _InformationCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TACIA collaborates with individual experts, professionals, '
                  'schools, colleges, universities, churches and communities. '
                  'These partnerships provide guidance, support, experience '
                  'and networks that help ensure identified talents are '
                  'recognised and nurtured.',
                ),
                SizedBox(height: 14),
                Text(
                  'The organisation seeks to strengthen these relationships '
                  'through:',
                ),
                SizedBox(height: 10),
                _BulletItem(text: 'Establishment of TACIA Clubs in schools and universities.'),
                _BulletItem(text: 'Termly and semester visits.'),
                _BulletItem(text: 'Talent exhibitions.'),
                _BulletItem(text: 'Continuous talent identification and development.'),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const _InformationCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A GLOBAL COMMUNITY',
                  style: TextStyle(
                    color: Brand.purpleBright,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'TACIA looks beyond local boundaries. Through international '
                  'collaboration and cross-cultural exchange, young people '
                  'can connect with counterparts from different parts of '
                  'the world, share experiences and celebrate diversity.\n\n'
                  'This global perspective enriches young people’s experiences '
                  'and contributes to a more interconnected world, including '
                  'through shared efforts to address societal challenges.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '13',
            title: 'Our leadership',
            subtitle: 'The leadership structure described in the TACIA concept.',
          ),
          const _InformationCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TACIA is headed by a Chief Executive Officer, who is also '
                  'the founder and vision bearer. The CEO is supported by '
                  'dedicated senior management drawn from different '
                  'professional backgrounds.',
                ),
                SizedBox(height: 14),
                _BulletItem(text: 'Chief Executive Officer'),
                _BulletItem(text: 'Director of Legal Affairs'),
                _BulletItem(text: 'Programmes/Projects Director'),
                _BulletItem(text: 'Finance and Operations Director'),
                SizedBox(height: 10),
                Text(
                  'Together, the leadership team provides direction, '
                  'oversight and support to help the organisation pursue '
                  'its mission, vision and objectives.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          const _SectionHeading(
            number: '14',
            title: 'Our commitment',
            subtitle: 'A future in which talent has a platform.',
          ),
          const _InformationCard(
            child: Text(
              'TACIA believes that every young person should have an '
              'opportunity to discover, develop and express their natural '
              'abilities.\n\n'
              'Through talent platforms, capacity building, partnerships '
              'and the use of technology, TACIA seeks to contribute to a '
              'future where African young people can make meaningful '
              'contributions locally and globally through their talents.\n\n'
              'We look forward to working with every opportunity and '
              'partnership that can make a significant impact in the '
              'world of talent.',
            ),
          ),

          const SizedBox(height: 25),
          const _AboutClosing(),
          const SizedBox(height: 22),
          const Text(
            'For enquiries and organisational contact:',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Brand.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '+256 778 021 860  ·  +256 705 934 689',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Brand.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'TACIA INITIATIVES LIMITED',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Brand.ink,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'TALENTS CALLING IN AFRICA',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Brand.muted,
              fontSize: 11,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutHero extends StatelessWidget {
  const _AboutHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: const Color(0xFF100D19),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Brand.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TACIA INITIATIVES LIMITED',
            style: TextStyle(
              color: Brand.purpleBright,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: 13),
          Text(
            'TALENTS CALLING IN AFRICA',
            style: TextStyle(
              color: Brand.ink,
              fontSize: 25,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
          SizedBox(height: 13),
          Text(
            'The African Wave for Talent Expo.',
            style: TextStyle(
              color: Brand.purpleBright,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 13),
          Text(
            'Discovering potential. Developing talent. Creating opportunities.',
            style: TextStyle(
              color: Brand.muted,
              height: 1.6,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Brand.deepPurple,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: Brand.border),
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: Brand.purpleBright,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Brand.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Brand.muted,
                    fontSize: 11,
                    height: 1.4,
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

class _InformationCard extends StatelessWidget {
  const _InformationCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Brand.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Brand.border),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: Brand.muted,
          fontSize: 13,
          height: 1.7,
        ),
        child: child,
      ),
    );
  }
}

class _NumberedItem extends StatelessWidget {
  const _NumberedItem({
    required this.number,
    required this.text,
  });

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              color: Brand.purpleBright,
              fontWeight: FontWeight.w900,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: Brand.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Brand.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: Brand.purpleBright, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Brand.ink,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Brand.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Brand.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Brand.deepPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Brand.purpleBright, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Brand.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Brand.muted,
                    fontSize: 12,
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

class _PillarItem extends StatelessWidget {
  const _PillarItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Brand.purpleBright, size: 23),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Brand.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  color: Brand.muted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BulletItem extends StatelessWidget {
  const _BulletItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(
              Icons.circle,
              size: 6,
              color: Brand.purpleBright,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Brand.deepPurple,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Brand.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Brand.ink,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AboutClosing extends StatelessWidget {
  const _AboutClosing();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: const Color(0xFF100D19),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Brand.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: Brand.purpleBright,
            size: 27,
          ),
          SizedBox(height: 12),
          Text(
            'THE GIANT WITHIN',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Brand.purpleBright,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Never let the giant inside you sleep. Discover your talent, '
            'develop your abilities and use them to make a meaningful impact.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Brand.ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.6,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'SHALOM.',
            style: TextStyle(
              color: Brand.muted,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
