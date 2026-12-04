import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../models/charger.dart';
import '../widgets/charger_status_badge.dart';


class ChargerStatusScreen extends StatefulWidget {
  final String chargerId;


  const ChargerStatusScreen({
    super.key,
    required this.chargerId,
  });


  @override
  State<ChargerStatusScreen> createState() =>
      _ChargerStatusScreenState();
}


class _ChargerStatusScreenState
    extends State<ChargerStatusScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore
      .instanceFor(
    app: Firebase.app(),
    databaseId: 'ojasgore',
  );


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16A34A),
        foregroundColor: Colors.white,
        title: const Text('Charger Status'),
      ),
      body: SafeArea(
        child: StreamBuilder<
            DocumentSnapshot<Map<String, dynamic>>>(
          stream: _firestore
              .collection('chargers')
              .doc(widget.chargerId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }


            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Could not load charger status.',
                ),
              );
            }


            final data = snapshot.data?.data();


            if (data == null) {
              return const Center(
                child: Text('Charger not found.'),
              );
            }


            final charger = Charger.fromFirestore(
              widget.chargerId,
              data,
            );


            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                charger.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight:
                                      FontWeight.bold,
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
                              Icons
                                  .location_on_outlined,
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


                        const SizedBox(height: 20),


                        _StatusRow(
                          label: 'Status',
                          value: charger.status,
                        ),


                        _StatusRow(
                          label: 'Price',
                          value:
                              '₹${charger.pricePerKwh.toStringAsFixed(0)}/kWh',
                        ),


                        _StatusRow(
                          label: 'Charger ID',
                          value: charger.chargerId,
                        ),
                      ],
                    ),
                  ),


                  const SizedBox(height: 24),


                  const Text(
                    'Live Updates',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),


                  const SizedBox(height: 12),


                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.bolt,
                          color: Color(0xFF16A34A),
                        ),


                        const SizedBox(width: 12),


                        Expanded(
                          child: Text(
                            'This screen updates automatically when Firestore changes.',
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),


                  const SizedBox(height: 24),


                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets
                            .symmetric(
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Back to Home',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}


class _StatusRow extends StatelessWidget {
  final String label;
  final String value;


  const _StatusRow({
    required this.label,
    required this.value,
  });


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),


          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}