import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';

import '../../../database/database_service.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../../home/controllers/car_controller.dart';
import '../../../core/widgets/car_card.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/empty_state.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  final List<String> _suggestedBrands = ['Tesla', 'Porsche', 'Audi', 'Ford', 'Mercedes'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final carController = Provider.of<CarController>(context, listen: false);
      _searchController.text = carController.searchQuery;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChange(String text, String email, CarController carController) {
    carController.setSearchQuery(text, userEmail: email);
  }

  void _onSuggestionTap(String brand, String email, CarController carController) {
    _searchController.text = brand;
    carController.setSearchQuery(brand, userEmail: email);
    _focusNode.unfocus();
  }

  void _openFiltersSheet(CarController carController) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;

          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? theme.colorScheme.surface : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const Gap(20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Cars',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          carController.clearFilters();
                          setModalState(() {
                            // Sync state changes in modal
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('Reset All'),
                      ),
                    ],
                  ),
                  const Divider(),
                  const Gap(16),

                  // Sort By
                  const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const Gap(10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Popular', 'Price: Low to High', 'Price: High to Low', 'Rating'].map((option) {
                      final isSelected = carController.sortBy == option;
                      return ChoiceChip(
                        label: Text(option),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val) {
                            setModalState(() {
                              carController.updateFilters(sortBy: option);
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const Gap(24),

                  // Price range slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Price per Day', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(
                        '₹${carController.priceRange.start.toStringAsFixed(0)} - ₹${carController.priceRange.end.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const Gap(10),
                  RangeSlider(
                    values: carController.priceRange,
                    min: 5000.0,
                    max: 50000.0,
                    divisions: 45,
                    activeColor: theme.colorScheme.primary,
                    inactiveColor: theme.colorScheme.primary.withOpacity(0.15),
                    onChanged: (values) {
                      setModalState(() {
                        carController.updateFilters(priceRange: values);
                      });
                    },
                  ),
                  const Gap(24),

                  // Transmission
                  const Text('Transmission', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const Gap(10),
                  Row(
                    children: [
                      _buildFilterOption(
                        label: 'All',
                        isSelected: carController.selectedTransmission == null,
                        onTap: () => setModalState(() => carController.updateFilters(transmission: null)),
                        theme: theme,
                      ),
                      const Gap(8),
                      _buildFilterOption(
                        label: 'Automatic',
                        isSelected: carController.selectedTransmission == 'Automatic',
                        onTap: () => setModalState(() => carController.updateFilters(transmission: 'Automatic')),
                        theme: theme,
                      ),
                      const Gap(8),
                      _buildFilterOption(
                        label: 'Manual',
                        isSelected: carController.selectedTransmission == 'Manual',
                        onTap: () => setModalState(() => carController.updateFilters(transmission: 'Manual')),
                        theme: theme,
                      ),
                    ],
                  ),
                  const Gap(24),

                  // Fuel
                  const Text('Fuel Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const Gap(10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFilterOption(
                        label: 'All',
                        isSelected: carController.selectedFuel == null,
                        onTap: () => setModalState(() => carController.updateFilters(fuel: null)),
                        theme: theme,
                      ),
                      _buildFilterOption(
                        label: 'Petrol',
                        isSelected: carController.selectedFuel == 'Petrol',
                        onTap: () => setModalState(() => carController.updateFilters(fuel: 'Petrol')),
                        theme: theme,
                      ),
                      _buildFilterOption(
                        label: 'Diesel',
                        isSelected: carController.selectedFuel == 'Diesel',
                        onTap: () => setModalState(() => carController.updateFilters(fuel: 'Diesel')),
                        theme: theme,
                      ),
                      _buildFilterOption(
                        label: 'Electric',
                        isSelected: carController.selectedFuel == 'Electric',
                        onTap: () => setModalState(() => carController.updateFilters(fuel: 'Electric')),
                        theme: theme,
                      ),
                    ],
                  ),
                  const Gap(24),

                  // Seats
                  const Text('Seats Count', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const Gap(10),
                  Row(
                    children: [
                      _buildFilterOption(
                        label: 'All',
                        isSelected: carController.selectedSeats == null,
                        onTap: () => setModalState(() => carController.updateFilters(seats: null)),
                        theme: theme,
                      ),
                      const Gap(8),
                      _buildFilterOption(
                        label: '4 Seats',
                        isSelected: carController.selectedSeats == 4,
                        onTap: () => setModalState(() => carController.updateFilters(seats: 4)),
                        theme: theme,
                      ),
                      const Gap(8),
                      _buildFilterOption(
                        label: '5 Seats',
                        isSelected: carController.selectedSeats == 5,
                        onTap: () => setModalState(() => carController.updateFilters(seats: 5)),
                        theme: theme,
                      ),
                    ],
                  ),
                  const Gap(32),

                  // Apply button
                  CustomButton(
                    text: 'APPLY FILTERS',
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Gap(16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final authController = Provider.of<AuthController>(context);
    final carController = Provider.of<CarController>(context);
    final email = authController.currentUser?.email ?? '';

    final db = DatabaseService.instance;
    final recentSearches = db.getRecentSearches(email);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Vehicles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            color: theme.colorScheme.primary,
            onPressed: () => _openFiltersSheet(carController),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Input Box
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 16),
                child: TextField(
                  controller: _searchController,
                  focusNode: _focusNode,
                  onChanged: (text) => _onSearchChange(text, email, carController),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (text) => _onSearchChange(text, email, carController),
                  style: TextStyle(
                    fontSize: 15,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search brand, model, or type...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              carController.setSearchQuery('', userEmail: email);
                            },
                          )
                        : null,
                  ),
                ),
              ).animate().fadeIn(duration: 300.ms),

              // Suggestion Brand Tags / Recent Searches
              if (_searchController.text.isEmpty && _focusNode.hasFocus) ...[
                // Brands Suggestions
                const Text(
                  'Recommended Searches',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const Gap(8),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _suggestedBrands.length,
                    itemBuilder: (context, index) {
                      final brand = _suggestedBrands[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ActionChip(
                          label: Text(brand),
                          onPressed: () => _onSuggestionTap(brand, email, carController),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    },
                  ),
                ),
                const Gap(24),

                // Recent History List
                if (recentSearches.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Searches',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      TextButton(
                        onPressed: () async {
                          await db.clearRecentSearches(email);
                          setState(() {});
                        },
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: recentSearches.length,
                      itemBuilder: (context, index) {
                        final search = recentSearches[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.history, size: 20),
                          title: Text(search, style: const TextStyle(fontSize: 14)),
                          trailing: const Icon(Icons.north_west, size: 16, color: Colors.grey),
                          onTap: () => _onSuggestionTap(search, email, carController),
                        );
                      },
                    ),
                  ),
                ] else
                  const Expanded(
                    child: Center(
                      child: Text('Type a query to search luxury cars.', style: TextStyle(color: Colors.grey)),
                    ),
                  ),
              ] else ...[
                // Main search result output
                Expanded(
                  child: carController.filteredCars.isEmpty
                      ? EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No Cars Match',
                          description: 'We could not locate any premium vehicles matching these filter tags. Try resetting filters.',
                          buttonText: 'Reset Filters',
                          onButtonPressed: () {
                            _searchController.clear();
                            carController.clearFilters();
                          },
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.only(top: 8, bottom: 80),
                          itemCount: carController.filteredCars.length,
                          itemBuilder: (context, index) {
                            final car = carController.filteredCars[index];
                            return CarCard(car: car, isHorizontal: false)
                                .animate()
                                .fadeIn(duration: 350.ms, delay: (index * 80).ms)
                                .slideY(begin: 0.05);
                          },
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
