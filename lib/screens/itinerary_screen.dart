import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/trip.dart';
import '../models/place.dart';
import '../providers/trip_provider.dart';
import '../utils/constants.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _destinationController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  List<Place> _selectedPlaces = [];

  @override
  void dispose() {
    _destinationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _saveTrip() {
    if (_formKey.currentState!.validate() &&
        _startDate != null &&
        _endDate != null) {
      final provider = Provider.of<TripProvider>(context, listen: false);

      final trip = Trip(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        destination: _destinationController.text.trim(),
        startDate: _startDate!,
        endDate: _endDate!,
        placeIds: _selectedPlaces.map((p) => p.id).toList(),
        placesData: _selectedPlaces.map((p) => p.toJson()).toList(),
        createdAt: DateTime.now(),
        notes: _notesController.text.trim(),
      );

      provider.saveTrip(trip);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Trip saved successfully!'),
          backgroundColor: AppConstants.secondaryColor,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Itinerary'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveTrip),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Destination
              TextFormField(
                controller: _destinationController,
                decoration: const InputDecoration(
                  labelText: 'Destination',
                  hintText: 'Enter destination name',
                  prefixIcon: Icon(Icons.place),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a destination';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.paddingMedium),

              // Date Selection
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, true),
                      child: Container(
                        padding: const EdgeInsets.all(
                          AppConstants.paddingMedium,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            AppConstants.borderRadiusMedium,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Start Date',
                              style: AppConstants.captionStyle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _startDate != null
                                  ? DateFormat(
                                      'MMM dd, yyyy',
                                    ).format(_startDate!)
                                  : 'Select date',
                              style: AppConstants.bodyStyle.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, false),
                      child: Container(
                        padding: const EdgeInsets.all(
                          AppConstants.paddingMedium,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            AppConstants.borderRadiusMedium,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'End Date',
                              style: AppConstants.captionStyle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _endDate != null
                                  ? DateFormat('MMM dd, yyyy').format(_endDate!)
                                  : 'Select date',
                              style: AppConstants.bodyStyle.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingMedium),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'Add any notes for your trip',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: AppConstants.paddingLarge),

              // Add Places Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Places to Visit', style: AppConstants.subheadingStyle),
                  TextButton.icon(
                    onPressed: () {
                      _showAddPlacesDialog();
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Places'),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingSmall),

              // Selected Places List
              if (_selectedPlaces.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppConstants.paddingLarge),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusMedium,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.add_location,
                          size: 48,
                          color: AppConstants.textSecondaryColor,
                        ),
                        const SizedBox(height: AppConstants.paddingSmall),
                        Text(
                          'No places added yet',
                          style: AppConstants.bodyStyle,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _selectedPlaces.length,
                  itemBuilder: (context, index) {
                    final place = _selectedPlaces[index];
                    return Card(
                      margin: const EdgeInsets.only(
                        bottom: AppConstants.paddingSmall,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.place,
                          color: AppConstants.primaryColor,
                        ),
                        title: Text(place.name),
                        subtitle: Text(
                          place.category ?? 'Tourist Place',
                          style: AppConstants.captionStyle,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          color: AppConstants.accentColor,
                          onPressed: () {
                            setState(() {
                              _selectedPlaces.removeAt(index);
                            });
                          },
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: AppConstants.paddingLarge),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveTrip,
                  child: const Padding(
                    padding: EdgeInsets.all(AppConstants.paddingMedium),
                    child: Text(
                      'Save Trip',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddPlacesDialog() {
    final provider = Provider.of<TripProvider>(context, listen: false);
    final availablePlaces = provider.searchResults
        .where((place) => !_selectedPlaces.contains(place))
        .toList();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Places'),
          content: SizedBox(
            width: double.maxFinite,
            child: availablePlaces.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(AppConstants.paddingLarge),
                    child: Text('Search for a destination first to add places'),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: availablePlaces.length,
                    itemBuilder: (context, index) {
                      final place = availablePlaces[index];
                      return ListTile(
                        leading: const Icon(Icons.add_circle_outline),
                        title: Text(place.name),
                        subtitle: Text(place.category ?? ''),
                        onTap: () {
                          setState(() {
                            _selectedPlaces.add(place);
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
