import 'package:flutter/material.dart';

import 'resume_data.dart' as data;
import 'widgets.dart';

void main() => runApp(const ResumeApp());

class ResumeApp extends StatefulWidget {
  const ResumeApp({super.key});

  @override
  State<ResumeApp> createState() => _ResumeAppState();
}

class _ResumeAppState extends State<ResumeApp> {
  bool _dark = true;

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor:
          dark ? const Color(0xFF0A0F1C) : const Color(0xFFF2F5FA),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF22D3EE),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFF22D3EE) : const Color(0xFF0E7490),
        onPrimary: dark ? const Color(0xFF06222A) : Colors.white,
        secondary: dark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5),
        surface: dark ? const Color(0xFF121A2B) : Colors.white,
        onSurface: dark ? const Color(0xFFE6EBF5) : const Color(0xFF172033),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${data.name} | ${data.role}',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: ResumePage(
        dark: _dark,
        onToggleTheme: () => setState(() => _dark = !_dark),
      ),
    );
  }
}

class ResumePage extends StatelessWidget {
  const ResumePage({
    super.key,
    required this.dark,
    required this.onToggleTheme,
  });

  final bool dark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: NetworkBackground()),
          SafeArea(
            child: SelectionArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(wide ? 32 : 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton.filledTonal(
                            onPressed: onToggleTheme,
                            tooltip: dark ? 'Light mode' : 'Dark mode',
                            icon: Icon(dark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const FadeIn(order: 0, child: _Hero()),
                        const SizedBox(height: 16),
                        FadeIn(
                          order: 1,
                          child: _BentoRow(
                            wide: wide,
                            flex: const [2, 1],
                            children: const [_ProfileCard(), _ContactCard()],
                          ),
                        ),
                        const SizedBox(height: 16),
                        FadeIn(
                          order: 2,
                          child: _BentoRow(
                            wide: wide,
                            flex: const [2, 1],
                            children: const [_ExperienceCard(), _SkillsCard()],
                          ),
                        ),
                        const SizedBox(height: 16),
                        FadeIn(
                          order: 3,
                          child: _BentoRow(
                            wide: wide,
                            flex: const [1, 1, 1],
                            children: const [
                              _EducationCard(),
                              _CertificationCard(),
                              _LanguageCard(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          '© ${DateTime.now().year} ${data.name} · Built with Flutter',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cards side by side on wide screens, stacked on phones.
class _BentoRow extends StatelessWidget {
  const _BentoRow({
    required this.wide,
    required this.flex,
    required this.children,
  });

  final bool wide;
  final List<int> flex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            children[i],
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(flex: flex[i], child: children[i]),
          ],
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 700;
    final align = compact ? TextAlign.center : TextAlign.start;

    final photo = Container(
      width: compact ? 150 : 190,
      height: compact ? 150 : 190,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [scheme.primary, scheme.secondary]),
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/photo.jpg',
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.7),
          semanticLabel: 'Photo of ${data.name}',
        ),
      ),
    );

    final info = Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          data.badge,
          textAlign: align,
          style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            colors: [scheme.onSurface, scheme.primary, scheme.secondary],
          ).createShader(bounds),
          child: Text(
            data.name,
            textAlign: align,
            style: TextStyle(
              fontSize: compact ? 40 : 64,
              height: 1.05,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          data.role,
          textAlign: align,
          style: TextStyle(fontSize: compact ? 20 : 26),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: compact ? WrapAlignment.center : WrapAlignment.start,
          children: [
            FilledButton.icon(
              onPressed: () =>
                  openLink(Uri(scheme: 'mailto', path: data.email)),
              icon: const Icon(Icons.mail_outline),
              label: const Text('Email me'),
            ),
            if (data.githubUrl.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => openLink(Uri.parse(data.githubUrl)),
                icon: const Icon(Icons.code),
                label: const Text('GitHub'),
              ),
            if (data.linkedInUrl.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => openLink(Uri.parse(data.linkedInUrl)),
                icon: const Icon(Icons.work_outline),
                label: const Text('LinkedIn'),
              ),
          ],
        ),
      ],
    );

    return BentoCard(
      child: compact
          ? SizedBox(
              width: double.infinity,
              child: Column(
                children: [photo, const SizedBox(height: 22), info],
              ),
            )
          : Row(
              children: [
                photo,
                const SizedBox(width: 36),
                Expanded(child: info),
              ],
            ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return const BentoCard(
      title: 'Profile',
      icon: Icons.person_outline,
      child: Text(data.profile, style: TextStyle(fontSize: 16, height: 1.7)),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context) {
    return const BentoCard(
      title: 'Contact',
      icon: Icons.alternate_email,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconLine(Icons.mail_outline, data.email),
          if (data.phone != '') _IconLine(Icons.phone_outlined, data.phone),
          _IconLine(Icons.location_on_outlined, data.location),
        ],
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }
}

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BentoCard(
      title: 'Experience',
      icon: Icons.lan_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            data.jobTitle,
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(data.jobPeriod, style: TextStyle(color: scheme.secondary)),
          const SizedBox(height: 16),
          for (final point in data.jobPoints)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 12),
                    child: Icon(Icons.circle, size: 7, color: scheme.primary),
                  ),
                  Expanded(
                    child: Text(point, style: const TextStyle(height: 1.5)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SkillsCard extends StatelessWidget {
  const _SkillsCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BentoCard(
      title: 'Skills',
      icon: Icons.bolt_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final group in data.skillGroups.entries) ...[
            Text(group.key,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skill in group.value)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.3)),
                    ),
                    child: Text(skill, style: const TextStyle(fontSize: 13)),
                  ),
              ],
            ),
            const SizedBox(height: 22),
          ],
        ],
      ),
    );
  }
}

class _EducationCard extends StatelessWidget {
  const _EducationCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BentoCard(
      title: 'Education',
      icon: Icons.school_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(data.school,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text(data.degree, style: TextStyle(height: 1.4)),
          const SizedBox(height: 8),
          Text('${data.studyYear} · ${data.studyPeriod}',
              style: TextStyle(color: scheme.secondary)),
        ],
      ),
    );
  }
}

class _CertificationCard extends StatelessWidget {
  const _CertificationCard();

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      title: 'Certifications',
      icon: Icons.verified_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final certificate in data.certifications)
            _IconLine(Icons.workspace_premium_outlined, certificate),
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      title: 'Languages',
      icon: Icons.translate,
      child: Column(
        children: [
          for (final (language, level, value) in data.languages)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text(language), Text(level)],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: value, minHeight: 6),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
