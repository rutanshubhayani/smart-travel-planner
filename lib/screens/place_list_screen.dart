import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/trip_provider.dart';
import '../utils/constants.dart';
import '../widgets/place_card.dart';
import '../widgets/weather_widget.dart';
import 'place_detail_screen.dart';
import 'itinerary_screen.dart';

class PlaceListScreen extends StatelessWidget {
  const PlaceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<TripProvider>(
          builder: (context, provider, child) {
            return Text(
              provider.currentDestination,
              style: AppConstants.subheadingStyle,
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ItineraryScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<TripProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppConstants.accentColor,
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: AppConstants.bodyStyle,
                    ),
                    const SizedBox(height: AppConstants.paddingLarge),
                    ElevatedButton(
                      onPressed: () {
                        provider.clearError();
                        Navigator.pop(context);
                      },
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.searchResults.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.search_off,
                    size: 64,
                    color: AppConstants.textSecondaryColor,
                  ),
                  const SizedBox(height: AppConstants.paddingMedium),
                  Text('No places found', style: AppConstants.subheadingStyle),
                  const SizedBox(height: AppConstants.paddingSmall),
                  Text(
                    'Try searching for a different destination',
                    style: AppConstants.bodyStyle,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Weather Widget
              if (provider.currentWeather != null)
                WeatherWidget(weather: provider.currentWeather!),

              // Places List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  itemCount: provider.searchResults.length,
                  itemBuilder: (context, index) {
                    final place = provider.searchResults[index];
                    return PlaceCard(
                      place: place,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PlaceDetailScreen(place: place),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
