import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/place.dart';
import '../utils/constants.dart';

class PlaceDetailScreen extends StatelessWidget {
  final Place place;

  const PlaceDetailScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                place.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 10)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (place.imageUrl != null && place.imageUrl!.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: place.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppConstants.primaryColor.withOpacity(0.1),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        decoration: const BoxDecoration(
                          gradient: AppConstants.primaryGradient,
                        ),
                        child: const Icon(
                          Icons.place,
                          size: 80,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: const BoxDecoration(
                        gradient: AppConstants.primaryGradient,
                      ),
                      child: const Icon(
                        Icons.place,
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
                  // Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating and Category
                  Row(
                    children: [
                      if (place.rating != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.paddingSmall,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppConstants.secondaryColor,
                            borderRadius: BorderRadius.circular(
                              AppConstants.borderRadiusSmall,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                size: 16,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                place.rating!.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppConstants.paddingSmall),
                      ],
                      if (place.category != null)
                        Chip(
                          label: Text(
                            place.category!,
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: AppConstants.primaryColor
                              .withOpacity(0.1),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.paddingLarge),

                  // Description
                  Text('About', style: AppConstants.subheadingStyle),
                  const SizedBox(height: AppConstants.paddingSmall),
                  Text(
                    place.description.isNotEmpty
                        ? place.description
                        : 'No description available for this place.',
                    style: AppConstants.bodyStyle.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: AppConstants.paddingLarge),

                  // Location
                  if (place.address != null) ...[
                    Text('Location', style: AppConstants.subheadingStyle),
                    const SizedBox(height: AppConstants.paddingSmall),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: AppConstants.accentColor,
                          size: 20,
                        ),
                        const SizedBox(width: AppConstants.paddingSmall),
                        Expanded(
                          child: Text(
                            place.address!,
                            style: AppConstants.bodyStyle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.paddingLarge),
                  ],

                  // Coordinates
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    decoration: BoxDecoration(
                      color: AppConstants.backgroundColor,
                      borderRadius: BorderRadius.circular(
                        AppConstants.borderRadiusMedium,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Icon(
                              Icons.my_location,
                              color: AppConstants.primaryColor,
                            ),
                            const SizedBox(height: 4),
                            Text('Latitude', style: AppConstants.captionStyle),
                            Text(
                              place.latitude.toStringAsFixed(4),
                              style: AppConstants.bodyStyle.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Icon(
                              Icons.explore,
                              color: AppConstants.primaryColor,
                            ),
                            const SizedBox(height: 4),
                            Text('Longitude', style: AppConstants.captionStyle),
                            Text(
                              place.longitude.toStringAsFixed(4),
                              style: AppConstants.bodyStyle.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
