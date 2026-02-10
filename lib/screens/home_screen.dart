import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/trip_provider.dart';
import '../utils/constants.dart';
import '../widgets/search_bar_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      final provider = Provider.of<TripProvider>(context, listen: false);
      provider.searchDestination(query);
      Navigator.pushNamed(context, '/places');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, Traveler! 👋',
                          style: AppConstants.headingStyle.copyWith(
                            fontSize: 28,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Where do you want to go?',
                          style: AppConstants.bodyStyle,
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.bookmark, size: 28),
                      color: AppConstants.primaryColor,
                      onPressed: () {
                        Navigator.pushNamed(context, '/saved-trips');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.paddingLarge),

                // Search Bar
                SearchBarWidget(
                  controller: _searchController,
                  onSearch: _performSearch,
                ),
                const SizedBox(height: AppConstants.paddingLarge),

                // Popular Destinations
                Text(
                  'Popular Destinations',
                  style: AppConstants.subheadingStyle,
                ),
                const SizedBox(height: AppConstants.paddingMedium),

                _buildPopularDestinations(),

                const SizedBox(height: AppConstants.paddingLarge),

                // Upcoming Trips
                Consumer<TripProvider>(
                  builder: (context, provider, child) {
                    final upcomingTrips = provider.getUpcomingTrips();

                    if (upcomingTrips.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upcoming Trips',
                          style: AppConstants.subheadingStyle,
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: upcomingTrips.length,
                          itemBuilder: (context, index) {
                            return _buildTripCard(upcomingTrips[index]);
                          },
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPopularDestinations() {
    final destinations = [
      {'name': 'Paris', 'country': 'France', 'icon': '🗼'},
      {'name': 'Tokyo', 'country': 'Japan', 'icon': '🗾'},
      {'name': 'New York', 'country': 'USA', 'icon': '🗽'},
      {'name': 'London', 'country': 'UK', 'icon': '🏰'},
      {'name': 'Dubai', 'country': 'UAE', 'icon': '🏜️'},
      {'name': 'Rome', 'country': 'Italy', 'icon': '🏛️'},
    ];

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: destinations.length,
        itemBuilder: (context, index) {
          final dest = destinations[index];
          return GestureDetector(
            onTap: () {
              _searchController.text = dest['name']!;
              _performSearch();
            },
            child: Container(
              width: 120,
              margin: const EdgeInsets.only(right: AppConstants.paddingMedium),
              decoration: BoxDecoration(
                gradient: AppConstants.primaryGradient,
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusMedium,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(dest['icon']!, style: const TextStyle(fontSize: 40)),
                  const SizedBox(height: AppConstants.paddingSmall),
                  Text(
                    dest['name']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    dest['country']!,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTripCard(trip) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppConstants.paddingMedium),
        leading: Container(
          padding: const EdgeInsets.all(AppConstants.paddingSmall),
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
          ),
          child: const Icon(
            Icons.flight_takeoff,
            color: AppConstants.primaryColor,
          ),
        ),
        title: Text(
          trip.destination,
          style: AppConstants.subheadingStyle.copyWith(fontSize: 16),
        ),
        subtitle: Text(
          '${trip.startDate.day}/${trip.startDate.month}/${trip.startDate.year} - ${trip.endDate.day}/${trip.endDate.month}/${trip.endDate.year}',
          style: AppConstants.captionStyle,
        ),
        trailing: Text(
          '${trip.durationInDays} days',
          style: AppConstants.bodyStyle.copyWith(
            color: AppConstants.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
