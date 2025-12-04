import 'package:flutter/material.dart';
import '../controllers/auth.dart';
import '../controllers/api.dart';
import 'login.dart';
import 'favorite.dart';
import 'detail.dart';
import '../models/restaurant.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String _username = '';
  final Auth _Auth = Auth();
  final Api _Api = Api();
  List<Restaurant> _searchResults = [];
  bool _isLoading = false;
  String _selectedCategory = 'Semua';

  final List<String> _categories = [
    'Semua',
    'Italia',
    'Modern',
    'Sunda',
    'Jawa',
    'Bali',
  ];

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _fetchRestaurantsByCategory('Semua');
  }

  void _loadUsername() async {
    final String? user = await _Auth.getUsername();
    setState(() {
      _username = user ?? 'User';
    });
  }

  void _logout() async {
    await _Auth.logout();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logout Berhasil!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
        (route) => false,
      );
    }
  }

  void _goToFavorite() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const Favorite()),
    );
  }

  Future<void> _fetchRestaurantsByCategory(String category) async {
    setState(() {
      _isLoading = true;
      _selectedCategory = category;
    });
    try {
      List<Restaurant> results;
      if (category == 'Semua') {
        results = await _Api.searchRestaurants('');
      } else {
        results = await _Api.searchRestaurants(category);
      }
      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _searchResults = [];
        _isLoading = false;
      });
    }
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: _categories.map((cat) {
          final bool selected = cat == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat),
              selected: selected,
              selectedColor: Colors.orange,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
              onSelected: (_) => _fetchRestaurantsByCategory(cat),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_searchResults.isEmpty) {
      return const Center(child: Text('Restoran tidak ditemukan!'));
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final restaurant = _searchResults[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                'https://restaurant-api.dicoding.dev/images/small/${restaurant.pictureId}',
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (ctx, _, __) => Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image),
                ),
              ),
            ),
            title: Text(
              restaurant.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${restaurant.city} • ⭐ ${restaurant.rating}'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      DetailScreen(restaurantId: restaurant.id),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Halo, $_username !"),
        actions: [
          IconButton(
            onPressed: _goToFavorite,
            icon: const Icon(Icons.favorite),
            tooltip: 'Favourite',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(child: _buildSearchResults()),
        ],
      ),
    );
  }
}
