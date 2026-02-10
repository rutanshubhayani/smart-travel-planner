import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/trip_provider.dart';
import '../utils/constants.dart';

class SavedTripsScreen extends StatelessWidget {
  const SavedTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Trips')),
      body: Consumer<TripProvider>(
        builder: (context, provider, child) {
          if (provider.savedTrips.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.luggage,
                    size: 80,
                    color: AppConstants.textSecondaryColor,
                  ),
                  const SizedBox(height: AppConstants.paddingMedium),
                  Text('No Saved Trips', style: AppConstants.subheadingStyle),
                  const SizedBox(height: AppConstants.paddingSmall),
                  Text(
                    'Start planning your next adventure!',
                    style: AppConstants.bodyStyle,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            itemCount: provider.savedTrips.length,
            itemBuilder: (context, index) {
              final trip = provider.savedTrips[index];
              return _buildTripCard(context, trip, provider);
            },
          );
        },
      ),
    );
  }

  Widget _buildTripCard(BuildContext context, trip, TripProvider provider) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (trip.isUpcoming) {
      statusColor = AppConstants.primaryColor;
      statusText = 'Upcoming';
      statusIcon = Icons.upcoming;
    } else if (trip.isOngoing) {
      statusColor = AppConstants.secondaryColor;
      statusText = 'Ongoing';
      statusIcon = Icons.flight_takeoff;
    } else {
      statusColor = AppConstants.textSecondaryColor;
      statusText = 'Completed';
      statusIcon = Icons.check_circle;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        onTap: () {
          _showTripDetails(context, trip, provider);
        },
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      trip.destination,
                      style: AppConstants.subheadingStyle,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingSmall,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        AppConstants.borderRadiusSmall,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(statusIcon, size: 14, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingSmall),

              // Dates
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: AppConstants.textSecondaryColor,
                  ),
                  const SizedBox(width: AppConstants.paddingSmall),
                  Text(
                    '${dateFormat.format(trip.startDate)} - ${dateFormat.format(trip.endDate)}',
                    style: AppConstants.bodyStyle,
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingSmall),

              // Duration and Places
              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 16,
                    color: AppConstants.textSecondaryColor,
                  ),
                  const SizedBox(width: AppConstants.paddingSmall),
                  Text(
                    '${trip.durationInDays} days',
                    style: AppConstants.bodyStyle,
                  ),
                  const SizedBox(width: AppConstants.paddingMedium),
                  const Icon(
                    Icons.place,
                    size: 16,
                    color: AppConstants.textSecondaryColor,
                  ),
                  const SizedBox(width: AppConstants.paddingSmall),
                  Text(
                    '${trip.places.length} places',
                    style: AppConstants.bodyStyle,
                  ),
                ],
              ),

              // Notes
              if (trip.notes != null && trip.notes!.isNotEmpty) ...[
                const SizedBox(height: AppConstants.paddingSmall),
                Text(
                  trip.notes!,
                  style: AppConstants.captionStyle.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showTripDetails(BuildContext context, trip, TripProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.borderRadiusLarge),
        ),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppConstants.textSecondaryColor.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingMedium),

                  // Title and Delete Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          trip.destination,
                          style: AppConstants.headingStyle,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        color: AppConstants.accentColor,
                        onPressed: () {
                          _confirmDelete(context, trip, provider);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.paddingMedium),

                  // Places List
                  Text('Places to Visit', style: AppConstants.subheadingStyle),
                  const SizedBox(height: AppConstants.paddingSmall),

                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: trip.places.length,
                      itemBuilder: (context, index) {
                        final place = trip.places[index];
                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: AppConstants.paddingSmall,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppConstants.primaryColor
                                  .withOpacity(0.1),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: AppConstants.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(place.name),
                            subtitle: Text(place.category ?? 'Tourist Place'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, trip, TripProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Trip'),
          content: Text(
            'Are you sure you want to delete the trip to ${trip.destination}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.deleteTrip(trip.id);
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close bottom sheet
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Trip deleted'),
                    backgroundColor: AppConstants.accentColor,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.accentColor,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
