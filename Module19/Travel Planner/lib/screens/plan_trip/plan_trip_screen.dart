import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/trip_provider.dart';
import '../trip_detail/trip_detail_screen.dart';

class PlanTripScreen extends StatefulWidget {
  final String? initialDestination;

  const PlanTripScreen({super.key, this.initialDestination});

  @override
  State<PlanTripScreen> createState() => _PlanTripScreenState();
}

class _PlanTripScreenState extends State<PlanTripScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _destinationController;
  int _durationDays = 3;
  String _selectedBudget = 'Moderate';
  String _selectedStyle = 'Culture & Sightseeing';

  final List<String> _popularDestinations = [
    'Paris, France',
    'Tokyo, Japan',
    'Bali, Indonesia',
    'New York, USA',
    'Rome, Italy',
    'Bangkok, Thailand',
  ];

  final List<String> _budgets = ['Budget', 'Moderate', 'Luxury'];

  final List<String> _travelStyles = [
    'Culture & Sightseeing',
    'Foodie & Dining',
    'Adventure & Nature',
    'Relaxation & Beach',
    'Family & Kids',
  ];

  final List<String> _availableInterests = [
    'Historical Landmarks',
    'Street Food',
    'Museums & Art',
    'Hiking & Trails',
    'Nightlife',
    'Shopping',
    'Photography',
  ];

  final List<String> _selectedInterests = [];

  @override
  void initState() {
    super.initState();
    _destinationController =
        TextEditingController(text: widget.initialDestination ?? '');
  }

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  void _generate() async {
    if (!_formKey.currentState!.validate()) return;

    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final userId = authProvider.user?.uid ?? 'guest';

    final trip = await tripProvider.generateTrip(
      userId: userId,
      destination: _destinationController.text.trim(),
      durationDays: _durationDays,
      budgetCategory: _selectedBudget,
      travelStyle: _selectedStyle,
      interests: _selectedInterests,
    );

    if (!mounted) return;

    if (trip != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TripDetailScreen(trip: trip, isNewPlan: true),
        ),
      );
    } else if (tripProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tripProvider.error!),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tripProvider = Provider.of<TripProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan AI Itinerary'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Destination Input
                Text(
                  'Where are you going?',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _destinationController,
                  decoration: InputDecoration(
                    hintText: 'e.g. Kyoto, Japan or Barcelona',
                    prefixIcon: const Icon(Icons.location_city_rounded),
                    suffixIcon: _destinationController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _destinationController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter a destination';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Popular Destination Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _popularDestinations.map((dest) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ActionChip(
                          avatar: const Icon(Icons.trending_up_rounded, size: 16),
                          label: Text(dest),
                          onPressed: () {
                            setState(() {
                              _destinationController.text = dest;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 28),

                // Duration Slider
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Trip Duration',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$_durationDays ${_durationDays == 1 ? 'Day' : 'Days'}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _durationDays.toDouble(),
                  min: 1,
                  max: 14,
                  divisions: 13,
                  label: '$_durationDays Days',
                  onChanged: (val) {
                    setState(() {
                      _durationDays = val.toInt();
                    });
                  },
                ),
                const SizedBox(height: 24),

                // Budget Choice Chips
                Text(
                  'Select Budget',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: _budgets.map((b) {
                    final selected = _selectedBudget == b;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ChoiceChip(
                          label: Center(
                            child: Text(
                              b,
                              style: TextStyle(
                                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                          selected: selected,
                          onSelected: (val) {
                            if (val) {
                              setState(() {
                                _selectedBudget = b;
                              });
                            }
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Travel Style Dropdown / Choice
                Text(
                  'Travel Style',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _travelStyles.map((style) {
                    final selected = _selectedStyle == style;
                    return ChoiceChip(
                      label: Text(style),
                      selected: selected,
                      onSelected: (val) {
                        if (val) {
                          setState(() {
                            _selectedStyle = style;
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Interests Filter
                Text(
                  'Specific Interests (Optional)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableInterests.map((interest) {
                    final selected = _selectedInterests.contains(interest);
                    return FilterChip(
                      label: Text(interest),
                      selected: selected,
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedInterests.add(interest);
                          } else {
                            _selectedInterests.remove(interest);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 36),

                // Generate Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: tripProvider.isGenerating ? null : _generate,
                    icon: tripProvider.isGenerating
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.auto_awesome_rounded),
                    label: Text(
                      tripProvider.isGenerating
                          ? 'Consulting AI Travel Expert...'
                          : 'Generate AI Travel Plan',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
