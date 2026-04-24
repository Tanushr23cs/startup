import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProjectCard extends StatelessWidget {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String createdByName;
  final String? createdByImage;
  final List<String> techStack;
  final String status;
  final int upvotes;
  final bool isUpvoted;
  final int members;
  final VoidCallback onTap;
  final VoidCallback onUpvoteTap;
  final VoidCallback onJoinTap;

  const ProjectCard({
    Key? key,
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.createdByName,
    this.createdByImage,
    this.techStack = const [],
    this.status = 'planning',
    this.upvotes = 0,
    this.isUpvoted = false,
    this.members = 1,
    required this.onTap,
    required this.onUpvoteTap,
    required this.onJoinTap,
  }) : super(key: key);

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF10b981);
      case 'in-progress':
        return const Color(0xFFF59E0B);
      case 'planning':
        return const Color(0xFF4F46E5);
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'in-progress':
        return 'In Progress';
      default:
        return status[0].toUpperCase() + status.substring(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1a1f3a),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl != null)
              Container(
                height: 180,
                width: double.infinity,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 180,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[800],
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[800],
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color:
                              _getStatusColor(status).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getStatusLabel(status),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Author
                  Row(
                    children: [
                      if (createdByImage != null)
                        CircleAvatar(
                          radius: 20,
                          backgroundImage:
                              CachedNetworkImageProvider(
                                  createdByImage!),
                        )
                      else
                        CircleAvatar(
                          radius: 20,
                          child: Text(
                            createdByName.isEmpty
                                ? '?'
                                : createdByName[0]
                                    .toUpperCase(),
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              createdByName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'started a project',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white
                                    .withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  /// Title
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 8),

                  /// Description
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color:
                          Colors.white.withOpacity(0.7),
                      height: 1.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 12),

                  /// Tech Stack
                  if (techStack.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      children:
                          techStack.take(3).map((tech) {
                        return Container(
                          padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4F46E5)
                                .withOpacity(0.2),
                            borderRadius:
                                BorderRadius.circular(20),
                            border: Border.all(
                              color:
                                  const Color(0xFF4F46E5),
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            tech,
                            style: const TextStyle(
                              fontSize: 12,
                              color:
                                  Color(0xFF60A5FA),
                              fontWeight:
                                  FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 14),

                  /// Members
                  Row(
                    children: [
                      Icon(
                        Icons.people_outline,
                        color: Colors.white
                            .withOpacity(0.6),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$members members',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white
                              .withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  /// Actions (FIXED HERE ✅)
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: onUpvoteTap,
                          child: Row(
                            children: [
                              Icon(
                                isUpvoted
                                    ? Icons.favorite
                                    : Icons
                                        .favorite_outline,
                                color: isUpvoted
                                    ? Colors.red
                                    : Colors.white70,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                upvotes.toString(),
                                style: const TextStyle(
                                    fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ), // ✅ CLOSED PROPERLY
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}