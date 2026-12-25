import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/brand.dart';
import '../../core/firebase_services.dart';

class JoinTaciaScreen extends StatefulWidget {
  const JoinTaciaScreen({super.key});

  @override
  State<JoinTaciaScreen> createState() => _JoinTaciaScreenState();
}

class _JoinTaciaScreenState extends State<JoinTaciaScreen> {
  static const _paths = <_JoinPath>[
    _JoinPath('Participant', 'Develop your talent and take part in TACIA activities.', Icons.star_outline, 'participant'),
    _JoinPath('Mentor', 'Share your knowledge and guide emerging talents.', Icons.school_outlined, 'mentor'),
    _JoinPath('Volunteer', 'Contribute your time and skills to TACIA programmes.', Icons.volunteer_activism_outlined, 'volunteer'),
    _JoinPath('Partner', 'Collaborate with TACIA as an institution or organisation.', Icons.handshake_outlined, 'partner'),
    _JoinPath('Sponsor', 'Support talent development through financial or material contribution.', Icons.favorite_outline, 'sponsor'),
    _JoinPath('TACIA Club', 'Start or support a TACIA Club in a school or institution.', Icons.groups_2_outlined, 'club'),
  ];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _location = TextEditingController();
  final _organisation = TextEditingController();
  final _experience = TextEditingController();
  final _motivation = TextEditingController();
  String _type = 'participant';
  bool _sending = false;
  bool _consent = false;

  _JoinPath get _selected => _paths.firstWhere((path) => path.key == _type);

  String get _organisationPrompt {
    switch (_type) {
      case 'participant':
        return 'School / Institution (if applicable)';
      case 'mentor':
        return 'Professional affiliation / Organisation';
      case 'volunteer':
        return 'Organisation / Institution (if applicable)';
      case 'partner':
        return 'Name of partner organisation';
      case 'sponsor':
        return 'Company / Sponsoring organisation (if applicable)';
      case 'club':
        return 'School / Institution where the club will operate';
      default:
        return 'School / Organisation (if applicable)';
    }
  }

  String get _experiencePrompt {
    switch (_type) {
      case 'participant':
        return 'What talent or skill do you have, and what experience have you gained?';
      case 'mentor':
        return 'Describe your qualifications, expertise and relevant experience.';
      case 'volunteer':
        return 'What skills, experience or abilities can you contribute?';
      case 'partner':
        return 'Describe your organisation, its work and its capacity to collaborate.';
      case 'sponsor':
        return 'Describe the financial, material or other support you could provide.';
      case 'club':
        return 'Describe the proposed club leadership, team or institutional support.';
      default:
        return 'Your background or relevant experience';
    }
  }

  String get _motivationPrompt {
    switch (_type) {
      case 'participant':
        return 'What would you like to achieve or develop through TACIA?';
      case 'mentor':
        return 'Which talents or areas would you like to mentor, and how would you contribute?';
      case 'volunteer':
        return 'How would you like to support TACIA activities and programmes?';
      case 'partner':
        return 'What collaboration are you proposing, and how could it benefit both parties?';
      case 'sponsor':
        return 'Why would you like to support TACIA, and what impact would you like your contribution to make?';
      case 'club':
        return 'How would your TACIA Club identify, nurture and promote talent in your institution?';
      default:
        return 'Why would you like to join TACIA?';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _location.dispose();
    _organisation.dispose();
    _experience.dispose();
    _motivation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending || !_formKey.currentState!.validate()) return;
    if (!_consent) {
      _message('Please confirm that you have read and agree to the application privacy notice.');
      return;
    }
    final user = AppServices.auth.currentUser;
    if (user == null) {
      _message('Please sign in before submitting an application.');
      return;
    }
    final applicationType = _selected.label;
    final applicationKey = _type;

    setState(() => _sending = true);
    try {
      final doc = AppServices.db.collection('tacia_applications').doc();
      await doc.set({
        'uid': user.uid,
        'applicationType': applicationKey,
        'fullName': _name.text.trim(),
        'email': _email.text.trim(),
        'phone': _phone.text.trim(),
        'location': _location.text.trim(),
        'organisation': _organisation.text.trim(),
        'experience': _experience.text.trim(),
        'motivation': _motivation.text.trim(),
        'privacyConsent': true,
        'status': 'submitted',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;

      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => ApplicationSubmittedScreen(
            applicationType: applicationType,
            reference: doc.id.toUpperCase(),
          ),
        ),
      );
    } on FirebaseException catch (error) {
      if (mounted) {
        _message(error.code == 'permission-denied'
            ? 'Application submission is not enabled in the published Firestore rules yet. Ask the TACIA administrator to publish the supplied application rule.'
            : 'Your application could not be submitted. Check your connection and try again.');
      }
    } catch (_) {
      if (mounted) _message('Your application could not be submitted. Please try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Join TACIA', style: TextStyle(fontWeight: FontWeight.w900)), actions: [
          FutureBuilder<bool>(future: AppServices.isAdministrator(), builder: (context, snapshot) => snapshot.data == true ? IconButton(tooltip: 'Review applications', onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AdminTaciaApplicationsScreen())), icon: const Icon(Icons.fact_check_outlined)) : const SizedBox.shrink()),
          IconButton(tooltip: 'My applications', onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyTaciaApplicationsScreen())), icon: const Icon(Icons.assignment_outlined)),
        ]),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(21),
              decoration: BoxDecoration(
                color: const Color(0xFF100D19),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Brand.border),
              ),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('BECOME PART OF THE TACIA COMMUNITY', style: TextStyle(color: Brand.purpleBright, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8)),
                SizedBox(height: 12),
                Text('Your talent. Your experience. Your place.', style: TextStyle(color: Colors.white, fontSize: 24, height: 1.15, fontWeight: FontWeight.w900)),
                SizedBox(height: 9),
                Text('Choose how you would like to contribute to the African talent community.', style: TextStyle(color: Brand.muted, height: 1.5)),
              ]),
            ),
            const SizedBox(height: 22),
            const Text('Choose your pathway', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(height: 11),
            ..._paths.map((path) => _PathCard(path: path, selected: _type == path.key, onTap: () => setState(() => _type = path.key))),
            const SizedBox(height: 16),
            Text('Apply as a ${_selected.label}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(_selected.description, style: const TextStyle(color: Brand.muted, height: 1.45)),
            const SizedBox(height: 15),
            Form(
              key: _formKey,
              child: Column(children: [
                _input(_name, 'Full name', required: true, max: 100),
                _input(_email, 'Email address', required: true, max: 254, keyboard: TextInputType.emailAddress),
                _input(_phone, 'Phone number', required: true, max: 40, keyboard: TextInputType.phone),
                _input(_location, 'District / City and Country', max: 120),
                _input(_organisation, _organisationPrompt, max: 150),
                _input(_experience, _experiencePrompt, max: 1000, lines: 3),
                _input(_motivation, _motivationPrompt, required: true, max: 1500, lines: 4),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 3, bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF100D19),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Brand.border),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.privacy_tip_outlined,
                            color: Brand.purpleBright,
                            size: 19,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Application privacy information',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 9),
                      Text(
                        'The information you provide will be used to assess your application, contact you about your request and, where applicable, support administration of TACIA programmes. Please provide accurate information and only include details relevant to your application. Avoid submitting passwords, financial account details or other unnecessary sensitive information. Your information should be handled in accordance with applicable TACIA policies and data protection requirements.',
                        style: TextStyle(
                          color: Brand.muted,
                          fontSize: 11,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Submitting this form does not automatically grant membership, approval or participation.',
                        style: TextStyle(
                          color: Brand.purpleBright,
                          fontSize: 11,
                          height: 1.45,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                CheckboxListTile(
                  value: _consent,
                  onChanged: (value) => setState(() => _consent = value == true),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('I have read the application privacy information and agree that TACIA may use the information I provide to assess and respond to my application.', style: TextStyle(fontSize: 11, height: 1.4)),
                ),
                const SizedBox(height: 8),
                SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(onPressed: _sending ? null : _submit, icon: _sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_outlined), label: Text(_sending ? 'Submitting...' : 'Submit application'))),
                const SizedBox(height: 8),
                const Text('Submitting an application does not automatically grant membership or approval. TACIA will review your application and update its status.', textAlign: TextAlign.center, style: TextStyle(color: Brand.muted, fontSize: 11, height: 1.5)),
              ]),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyTaciaApplicationsScreen())), icon: const Icon(Icons.track_changes_outlined), label: const Text('Track my applications')),
          ],
        ),
      );
}


class ApplicationSubmittedScreen extends StatelessWidget {
  const ApplicationSubmittedScreen({
    super.key,
    required this.applicationType,
    required this.reference,
  });

  final String applicationType;
  final String reference;

  Future<void> _copyReference(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: reference));
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Application reference copied.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            'Application received',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      color: Brand.deepPurple.withValues(alpha: 0.42),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Brand.purpleBright,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: Brand.purpleBright,
                      size: 61,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'THANK YOU FOR APPLYING',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Brand.purpleBright,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Your application has been received!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 25,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your $applicationType application has been successfully submitted to TACIA.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Brand.muted,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 27),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF100D19),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Brand.border),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'YOUR APPLICATION REFERENCE',
                          style: TextStyle(
                            color: Brand.muted,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 13),
                        SelectableText(
                          reference,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Brand.purpleBright,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 13),
                        OutlinedButton.icon(
                          onPressed: () => _copyReference(context),
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          label: const Text('Copy reference'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Brand.border),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: Brand.purpleBright,
                          size: 20,
                        ),
                        SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            'Keep your reference number. TACIA will review your application and update its status. Submission does not automatically mean approval or membership.',
                            style: TextStyle(
                              color: Brand.muted,
                              fontSize: 12,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const MyTaciaApplicationsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.track_changes_outlined),
                      label: const Text('TRACK MY APPLICATIONS'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.home_outlined),
                      label: const Text('RETURN TO TACIA'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _JoinPath {
  const _JoinPath(this.label, this.description, this.icon, this.key);
  final String label;
  final String description;
  final IconData icon;
  final String key;
}

class _PathCard extends StatelessWidget {
  const _PathCard({required this.path, required this.selected, required this.onTap});
  final _JoinPath path;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: selected ? Brand.deepPurple.withValues(alpha: .38) : Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: selected ? Brand.purple : Brand.border, width: selected ? 1.5 : 1)),
            child: Row(children: [Icon(path.icon, color: Brand.purpleBright), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(path.label, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(path.description, style: const TextStyle(color: Brand.muted, fontSize: 11, height: 1.4))])), const SizedBox(width: 8), Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: Brand.purple)]),
          ),
        ),
      );
}

Widget _input(TextEditingController controller, String label, {bool required = false, int max = 500, int lines = 1, TextInputType? keyboard}) => Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        minLines: lines,
        maxLines: lines,
        maxLength: max,
        textCapitalization: TextCapitalization.sentences,
        validator: (value) {
          final text = value?.trim() ?? '';
          if (required && text.isEmpty) return 'This field is required.';
          if (label == 'Email address' && text.isNotEmpty && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) return 'Enter a valid email address.';
          return null;
        },
        decoration: InputDecoration(labelText: label, counterText: ''),
      ),
    );

class MyTaciaApplicationsScreen extends StatelessWidget {
  const MyTaciaApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Sign in to view your applications.')));
    return Scaffold(
      appBar: AppBar(title: const Text('My applications', style: TextStyle(fontWeight: FontWeight.w900))),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: AppServices.db.collection('tacia_applications').where('uid', isEqualTo: user.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Applications could not be loaded. Confirm that the TACIA application Firestore rule is published.')));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.docs.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(28), child: Text('You have not submitted an application yet. Your applications will appear here.')));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 9),
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data();
              final type = _prettyType(data['applicationType']);
              final status = _prettyStatus(data['status']);
              final created = data['createdAt'];
              final date = created is Timestamp ? '${created.toDate().day}/${created.toDate().month}/${created.toDate().year}' : 'Date pending';
              return Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: Brand.border)), child: Row(children: [const Icon(Icons.assignment_turned_in_outlined, color: Brand.purple, size: 26), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(type, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text('Submitted $date', style: const TextStyle(color: Brand.muted, fontSize: 11)), const SizedBox(height: 7), Text(status, style: const TextStyle(color: Brand.purpleBright, fontSize: 12, fontWeight: FontWeight.w900))]))]));
            },
          );
        },
      ),
    );
  }
}

String _prettyType(dynamic value) {
  if (value is! String || value.isEmpty) return 'TACIA application';
  return value == 'club' ? 'TACIA Club' : '${value[0].toUpperCase()}${value.substring(1)}';
}

String _prettyStatus(dynamic value) {
  switch (value) {
    case 'submitted': return 'Submitted';
    case 'under_review': return 'Under review';
    case 'more_information_required': return 'More information required';
    case 'shortlisted': return 'Shortlisted';
    case 'approved': return 'Approved';
    case 'declined': return 'Declined';
    default: return 'Status unavailable';
  }
}


class AdminTaciaApplicationsScreen extends StatelessWidget {
  const AdminTaciaApplicationsScreen({super.key});

  static const _statuses = <String>['under_review', 'more_information_required', 'shortlisted', 'approved', 'declined'];

  Future<void> _setStatus(
    BuildContext context,
    String id,
    String status,
  ) async {
    try {
      await AppServices.db.collection('tacia_applications').doc(id).update({
        'status': status,
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewNote': '',
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application status updated.')),
        );
      }
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.code == 'permission-denied'
                  ? 'Administrator permission is required.'
                  : 'The application could not be updated.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Review applications', style: TextStyle(fontWeight: FontWeight.w900))),
        body: FutureBuilder<bool>(
          future: AppServices.isAdministrator(),
          builder: (context, access) {
            if (!access.hasData) return const Center(child: CircularProgressIndicator());
            if (access.data != true) return const Center(child: Text('Administrator access is required.'));
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: AppServices.db.collection('tacia_applications').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text('Applications could not be loaded.'));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                if (snapshot.data!.docs.isEmpty) return const Center(child: Text('No applications have been submitted yet.'));
                return ListView.separated(
                  padding: const EdgeInsets.all(15),
                  itemCount: snapshot.data!.docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data = doc.data();
                    final name = data['fullName'] is String ? data['fullName'] as String : 'Applicant';
                    final type = _prettyType(data['applicationType']);
                    final status = _prettyStatus(data['status']);
                    final email = data['email'] is String ? data['email'] as String : '';
                    final phone = data['phone'] is String ? data['phone'] as String : '';
                    final location = data['location'] is String ? data['location'] as String : '';
                    final organisation = data['organisation'] is String ? data['organisation'] as String : '';
                    final experience = data['experience'] is String ? data['experience'] as String : '';
                    final motivation = data['motivation'] is String ? data['motivation'] as String : '';
                    final created = data['createdAt'];
                    final submittedDate = created is Timestamp
                        ? '${created.toDate().day}/${created.toDate().month}/${created.toDate().year}'
                        : 'Date pending';

                    return Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Brand.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.assignment_ind_outlined, color: Brand.purpleBright),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '$type · Submitted $submittedDate',
                            style: const TextStyle(color: Brand.muted, fontSize: 11),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            'Current status: $status',
                            style: const TextStyle(
                              color: Brand.purpleBright,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'CONTACT INFORMATION',
                            style: TextStyle(
                              color: Brand.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .8,
                            ),
                          ),
                          const SizedBox(height: 5),
                          if (email.isNotEmpty)
                            _applicationDetail(Icons.email_outlined, email),
                          if (phone.isNotEmpty)
                            _applicationDetail(Icons.phone_outlined, phone),
                          if (location.isNotEmpty)
                            _applicationDetail(Icons.location_on_outlined, location),
                          if (organisation.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'ORGANISATION',
                              style: TextStyle(
                                color: Brand.muted,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .8,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(organisation, style: const TextStyle(fontSize: 12, height: 1.4)),
                          ],
                          if (experience.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'EXPERIENCE & QUALIFICATIONS',
                              style: TextStyle(
                                color: Brand.muted,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .8,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(experience, style: const TextStyle(fontSize: 12, height: 1.5)),
                          ],
                          if (motivation.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'REASON FOR APPLYING',
                              style: TextStyle(
                                color: Brand.muted,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .8,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(motivation, style: const TextStyle(fontSize: 12, height: 1.5)),
                          ],
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: data['status'] is String && _statuses.contains(data['status'])
                                ? data['status'] as String
                                : null,
                            decoration: const InputDecoration(labelText: 'Update application status'),
                            items: _statuses
                                .map((value) => DropdownMenuItem(
                                      value: value,
                                      child: Text(_prettyStatus(value)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              if (value != null) _setStatus(context, doc.id, value);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      );
}

Widget _applicationDetail(IconData icon, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: Brand.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
