import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/charger.dart';
import '../services/charger_service.dart';
import '../services/user_service.dart';
import '../widgets/charger_status_badge.dart';
import 'charger_status_screen.dart';
import 'login_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});


  @override
  State<HomeScreen> createState() => _HomeScreenState();
}


class _HomeScreenState extends State<HomeScreen> {
  final chargerService = ChargerService();
  final userService = UserService();


  String userName = 'there';


  @override
  void initState() {
    super.initState();
    loadUserName();
  }


  Future<void> loadUserName() async {
    try {
      final profile = await userService.getUserProfile();


      if (profile != null && profile['name'] != null) {
        if (!mounted) return;


        setState(() {
          userName = profile['name'];
        });
      }
    } catch (_) {
      // Keep default greeting if profile cannot load
    }
  }


  void openChargerStatus(String chargerId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChargerStatusScreen(
          chargerId: chargerId,
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16A34A),
        foregroundColor: Colors.white,
        title: const Text('Voltgrid'),
        actions: [
          IconButton(
            onPressed: () async {
              await userService.logout();


              if (!mounted) return;


              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, $userName!',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),


              const SizedBox(height: 4),


              const Text(
                'Find and charge your EV',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),


              const SizedBox(height: 24),


              TextField(
                decoration: InputDecoration(
                  hintText: 'Search charging stations',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),


              const SizedBox(height: 24),


              const Text(
                'Find Charger',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),


              const SizedBox(height: 16),


              StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: chargerService.getChargers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }


                  if (snapshot.hasError) {
                    return const Text(
                      'Could not load chargers. Please try again.',
                    );
                  }


                  final documents = snapshot.data?.docs ?? [];


                  if (documents.isEmpty) {
                    return const Text(
                      'No chargers available yet.',
                    );
                  }


                  return ListView.builder(
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    itemCount: documents.length,
                    itemBuilder: (context, index) {
                      final charger = Charger.fromFirestore(
                        documents[index].id,
                        documents[index].data(),
                      );


                      return ChargerCard(
                        charger: charger,
                        onTap: () =>
                            openChargerStatus(charger.chargerId),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class ChargerCard extends StatelessWidget {
  final Charger charger;
  final VoidCallback onTap;


  const ChargerCard({
    super.key,
    required this.charger,
    required this.onTap,
  });


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    charger.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),


                ChargerStatusBadge(
                  status: charger.status,
                ),
              ],
            ),


            const SizedBox(height: 8),


            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: Colors.grey,
                ),


                const SizedBox(width: 4),


                Expanded(
                  child: Text(
                    charger.location,
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),


            const SizedBox(height: 12),


            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₹${charger.pricePerKwh.toStringAsFixed(0)}/kWh',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF16A34A),
                  ),
                ),


                const Text(
                  'View status',
                  style: TextStyle(
                    color: Color(0xFF16A34A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}