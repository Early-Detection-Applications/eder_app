import 'dart:math' as math;

import 'package:eder_app/app/app.dart';
import 'package:eder_app/core/core.dart';
import 'package:eder_app/core/error.dart';
import 'package:eder_app/data/repository/top_core_skill_repository.dart';
import 'package:eder_app/models/top_core_skill/top_core_skill_model.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';

class TopCoreSkillsScreen extends StatefulWidget {
  const TopCoreSkillsScreen({super.key});

  @override
  State<TopCoreSkillsScreen> createState() => _TopCoreSkillsScreenState();
}

class _TopCoreSkillsScreenState extends State<TopCoreSkillsScreen> {
  final TopCoreSkillRepository _repository = TopCoreSkillRepository();
  late Future<List<TopCoreSkillModel>> _skillsFuture;

  @override
  void initState() {
    super.initState();
    _skillsFuture = _loadSkills();
  }

  Future<List<TopCoreSkillModel>> _loadSkills() async {
    final response = await _repository.getList();
    return response.data;
  }

  void _retry() {
    setState(() {
      _skillsFuture = _loadSkills();
    });
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = math.min(
      120.0,
      math.max(16.0, MediaQuery.sizeOf(context).width * 0.078),
    );

    return Scaffold(
      backgroundColor: AppColor.primaryBold,
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        onPressed: openWhatsapp,
        backgroundColor: AppColor.green,
        child: const FaIcon(
          FontAwesomeIcons.whatsapp,
          color: AppColor.white,
          size: 32,
        ),
      ),
      drawer: const Drawer(
        backgroundColor: AppColor.primary,
        child: AppDrawer(),
      ),
      body: Column(
        children: [
          const Navbar(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                12,
                horizontalPadding,
                100,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KOMPETENSI UTAMA',
                          style: AppTextStyle.labelMd.copyWith(
                            color: AppColor.secondary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Top 10 Core Skills',
                          style: AppTextStyle.headlineLg.copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Kumpulan 10 keterampilan utama (core skills) yang esensial dalam membangun dan memperkuat kesiapan kerja (work readiness) di era industri modern.',
                          style: AppTextStyle.bodyLg.copyWith(
                            color: AppColor.gray,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  FutureBuilder<List<TopCoreSkillModel>>(
                    future: _skillsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                          width: 610,
                          height: 240,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      if (snapshot.hasError) {
                        return _buildError(snapshot.error!);
                      }

                      final skills = snapshot.data ?? [];
                      if (skills.isEmpty) return _buildEmpty();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var index = 0; index < skills.length; index++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 610,
                                ),
                                child: _TopCoreSkillCard(
                                  skill: skills[index],
                                  number: skills[index].urutan ?? index + 1,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(Object error) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 610),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColor.primary,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppErrorMessage.from(
                error,
                fallback: 'Core Skills gagal dimuat. Silakan coba lagi.',
              ),
              style: AppTextStyle.bodyMd.copyWith(color: AppColor.white),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: _retry, child: const Text('Coba Lagi')),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 610),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColor.primary,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          'Data Top 10 Core Skills belum tersedia.',
          style: AppTextStyle.bodyMd.copyWith(color: AppColor.gray),
        ),
      ),
    );
  }
}

class _TopCoreSkillCard extends StatefulWidget {
  final TopCoreSkillModel skill;
  final int number;

  const _TopCoreSkillCard({required this.skill, required this.number});

  @override
  State<_TopCoreSkillCard> createState() => _TopCoreSkillCardState();
}

class _TopCoreSkillCardState extends State<_TopCoreSkillCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final skill = widget.skill;
    final hasAdditional = skill.tambahan?.trim().isNotEmpty == true;
    final hasLink = skill.link?.trim().isNotEmpty == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: AppColor.primary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColor.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  size: 14,
                  color: AppColor.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'CORE SKILL #${widget.number}',
                  style: AppTextStyle.labelSm.copyWith(
                    color: AppColor.secondary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            skill.namaVariabel?.trim().isNotEmpty == true
                ? skill.namaVariabel!
                : 'Core Skill ${widget.number}',
            style: AppTextStyle.titleLg.copyWith(
              color: AppColor.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (skill.penjelasan?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 14),
            ClipRect(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: _isExpanded ? double.infinity : 72,
                ),
                child: Html(
                  data: skill.penjelasan!,
                  style: {
                    'body': Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      color: AppColor.white.withValues(alpha: 0.82),
                      fontSize: FontSize(AppTextStyle.bodyMd.fontSize ?? 14),
                      lineHeight: const LineHeight(1.6),
                    ),
                    'p': Style(margin: Margins.only(bottom: 8)),
                  },
                ),
              ),
            ),
            if (skill.penjelasan!.length > 160) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isExpanded ? 'Less' : 'More',
                      style: AppTextStyle.labelMd.copyWith(
                        color: AppColor.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColor.secondary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ],
          if (hasAdditional || hasLink) ...[
            const SizedBox(height: 24),
            Divider(color: AppColor.white.withValues(alpha: 0.12), height: 1),
            if (hasAdditional) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(
                    Icons.attach_file_rounded,
                    size: 14,
                    color: AppColor.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'INFORMASI TAMBAHAN',
                    style: AppTextStyle.labelSm.copyWith(
                      color: AppColor.gray,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColor.primaryBold,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Html(
                  data: skill.tambahan!,
                  style: {
                    'body': Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      color: AppColor.white.withValues(alpha: 0.9),
                      fontSize: FontSize(AppTextStyle.bodyMd.fontSize ?? 14),
                      lineHeight: const LineHeight(1.5),
                    ),
                    'p': Style(margin: Margins.only(bottom: 8)),
                  },
                ),
              ),
            ],
            if (hasLink) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _openLink(context, skill.link!),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Kunjungi Tautan'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColor.secondary,
                  side: BorderSide(
                    color: AppColor.secondary.withValues(alpha: 0.5),
                  ),
                  backgroundColor: AppColor.white.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _openLink(BuildContext context, String value) async {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasScheme) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan Core Skill tidak valid.')),
      );
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tautan tidak dapat dibuka.')),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppErrorMessage.from(
              error,
              fallback: 'Tautan tidak dapat dibuka. Silakan coba lagi.',
            ),
          ),
        ),
      );
    }
  }
}
