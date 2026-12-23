// Copyright 2026 ariefsetyonugroho
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'package:eder_app/app/app.dart';
import 'package:eder_app/core/core.dart';
import 'package:eder_app/models/kepakaran/kepakaran_model.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactCard extends StatelessWidget {
  final KepakaranModel data;

  const ContactCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        color: AppColor.primary400,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: SizedBox(
                  width: 104,
                  height: 104,
                  child: data.foto?.isNotEmpty == true
                      ? Image.network(
                          data.foto!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _buildPhotoPlaceholder(),
                        )
                      : _buildPhotoPlaceholder(),
                ),
              ),

              const SizedBox(height: 16.0),

              Text(
                data.nama?.trim().isNotEmpty == true ? data.nama! : '-',
                style: AppTextStyle.titleLg,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              if (data.institusi?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8.0),
                Text(
                  data.institusi!,
                  style: AppTextStyle.bodyMd.copyWith(color: AppColor.gray),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              if (data.email?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 20.0),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      final uri = Uri(
                        scheme: 'mailto',
                        path: data.email,
                        queryParameters: {'subject': 'Konsultasi'},
                      );

                      debugPrint('Email URI: $uri');

                      try {
                        final launched = await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );

                        debugPrint('Email launched: $launched');

                        if (!launched && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Tidak dapat membuka aplikasi email',
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        debugPrint('Error membuka email: $e');

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppErrorMessage.from(
                                e,
                                fallback:
                                    'Gagal membuka aplikasi email. Periksa apakah aplikasi email tersedia.',
                              ),
                            ),
                          ),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F5B68),
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.email, color: AppColor.secondary),
                        SizedBox(width: 16),
                        Text(
                          'Kirim Email',
                          style: TextStyle(
                            color: AppColor.secondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPlaceholder() {
    return Container(
      color: AppColor.secondary.withValues(alpha: 0.2),
      child: const Icon(Icons.person, color: AppColor.secondary, size: 44),
    );
  }
}
