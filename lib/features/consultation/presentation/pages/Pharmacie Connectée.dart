import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class PharmacyConnectPage extends StatefulWidget {
  final String? patientId;
  final String? prescriptionId;
  
  const PharmacyConnectPage({
    super.key,
    this.patientId,
    this.prescriptionId,
  });

  @override
  State<PharmacyConnectPage> createState() => _PharmacyConnectPageState();
}

class _PharmacyConnectPageState extends State<PharmacyConnectPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  MobileScannerController? _mobileScannerController;
  bool _isScanning = false;
  bool _showScanner = false;
  int _selectedTab = 0;
  String _scanResult = '';
  bool _showOrderDetails = false;
  Map<String, dynamic>? _selectedOrder;
  Timer? _deliveryTimer;
  
  // Médicaments populaires
  final List<Map<String, dynamic>> _popularMedications = [
    {
      'id': 'MED001',
      'name': 'Paracétamol 500mg',
      'description': 'Antidouleur et antipyrétique',
      'price': 500,
      'stock': 45,
      'category': 'Antidouleur',
      'requiresPrescription': false,
      'image': '💊',
    },
    {
      'id': 'MED002',
      'name': 'Amoxicilline 1g',
      'description': 'Antibiotique à large spectre',
      'price': 2500,
      'stock': 23,
      'category': 'Antibiotique',
      'requiresPrescription': true,
      'image': '🦠',
    },
    {
      'id': 'MED003',
      'name': 'Ventoline Spray',
      'description': 'Bronchodilatateur pour asthme',
      'price': 4500,
      'stock': 12,
      'category': 'Respiratoire',
      'requiresPrescription': true,
      'image': '🌬️',
    },
    {
      'id': 'MED004',
      'name': 'Ibuprofène 400mg',
      'description': 'Anti-inflammatoire non stéroïdien',
      'price': 800,
      'stock': 34,
      'category': 'Anti-inflammatoire',
      'requiresPrescription': false,
      'image': '🔥',
    },
    {
      'id': 'MED005',
      'name': 'Metformine 850mg',
      'description': 'Antidiabétique oral',
      'price': 1500,
      'stock': 28,
      'category': 'Diabète',
      'requiresPrescription': true,
      'image': '🩸',
    },
    {
      'id': 'MED006',
      'name': 'Atorvastatine 20mg',
      'description': 'Hypolipémiant',
      'price': 3200,
      'stock': 19,
      'category': 'Cardiologie',
      'requiresPrescription': true,
      'image': '❤️',
    },
  ];
  
  // Pharmacies partenaires
  final List<Map<String, dynamic>> _partnerPharmacies = [
    {
      'id': 'PH001',
      'name': 'Pharmacie du Plateau',
      'address': 'Rue 123, Cotonou',
      'distance': 1.2,
      'rating': 4.7,
      'deliveryTime': '15-30 min',
      'deliveryFee': 500,
      'open': true,
      'image': '🏥',
      'coordinates': {'lat': 6.3654, 'lng': 2.4183},
    },
    {
      'id': 'PH002',
      'name': 'Pharmacie Centrale',
      'address': 'Avenue 456, Cotonou',
      'distance': 2.5,
      'rating': 4.5,
      'deliveryTime': '30-45 min',
      'deliveryFee': 750,
      'open': true,
      'image': '💊',
      'coordinates': {'lat': 6.3664, 'lng': 2.4193},
    },
    {
      'id': 'PH003',
      'name': 'Pharma Express',
      'address': 'Boulevard 789, Cotonou',
      'distance': 3.1,
      'rating': 4.8,
      'deliveryTime': '20-35 min',
      'deliveryFee': 600,
      'open': true,
      'image': '🚚',
      'coordinates': {'lat': 6.3674, 'lng': 2.4203},
    },
    {
      'id': 'PH004',
      'name': 'Santé Plus',
      'address': 'Zone 101, Cotonou',
      'distance': 4.2,
      'rating': 4.3,
      'deliveryTime': '45-60 min',
      'deliveryFee': 1000,
      'open': false,
      'image': '➕',
      'coordinates': {'lat': 6.3684, 'lng': 2.4213},
    },
  ];
  
  // Commandes en cours
  final List<Map<String, dynamic>> _activeOrders = [
    {
      'id': 'ORD001',
      'patientName': 'Moussa Diallo',
      'pharmacyName': 'Pharmacie du Plateau',
      'status': 'en_preparation',
      'statusText': 'En préparation',
      'items': [
        {'medication': 'Paracétamol 500mg', 'quantity': 2, 'price': 500},
        {'medication': 'Amoxicilline 1g', 'quantity': 1, 'price': 2500},
      ],
      'total': 3500,
      'deliveryFee': 500,
      'totalWithDelivery': 4000,
      'deliveryAddress': 'Rue 123, Cotonou',
      'estimatedDelivery': '15:30',
      'orderTime': '2024-12-13 14:00',
      'deliveryProgress': 0.3,
    },
    {
      'id': 'ORD002',
      'patientName': 'Aminata Sow',
      'pharmacyName': 'Pharma Express',
      'status': 'en_livraison',
      'statusText': 'En livraison',
      'items': [
        {'medication': 'Ventoline Spray', 'quantity': 1, 'price': 4500},
      ],
      'total': 4500,
      'deliveryFee': 600,
      'totalWithDelivery': 5100,
      'deliveryAddress': 'Avenue 456, Cotonou',
      'estimatedDelivery': '16:00',
      'orderTime': '2024-12-13 13:30',
      'deliveryProgress': 0.7,
    },
  ];
  
  // Panier
  final List<Map<String, dynamic>> _cartItems = [];
  double _cartTotal = 0.0;
  double _deliveryFee = 0.0;
  Map<String, dynamic>? _selectedPharmacy;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    // Simuler une commande pour la démo
    if (widget.prescriptionId != null) {
      _simulatePrescriptionScan();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _mobileScannerController?.dispose();
    _deliveryTimer?.cancel();
    super.dispose();
  }

  void _simulatePrescriptionScan() {
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _cartItems.addAll([
          {
            'medication': 'Amoxicilline 1g',
            'quantity': 2,
            'price': 2500,
            'requiresPrescription': true,
          },
          {
            'medication': 'Paracétamol 500mg',
            'quantity': 1,
            'price': 500,
            'requiresPrescription': false,
          },
        ]);
        _calculateCartTotal();
      });
    });
  }

  void _startScanning() {
    setState(() {
      _showScanner = true;
      _isScanning = true;
    });
  }

  void _stopScanning() {
    setState(() {
      _showScanner = false;
      _isScanning = false;
    });
  }

  void _onQRDetect(BarcodeCapture capture) {
    if (_isScanning) {
      final barcode = capture.barcodes.first;
      if (barcode.rawValue != null) {
        setState(() {
          _scanResult = barcode.rawValue!;
          _isScanning = false;
          _showScanner = false;
        });
        
        // Traiter le scan
        _processQRCode(_scanResult);
      }
    }
  }

  void _processQRCode(String code) {
    // Simuler le traitement d'une ordonnance
    if (code.contains('PRESCRIPTION')) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Ordonnance scannée',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Médicaments ajoutés au panier',
            style: TextStyle(color: Colors.white.withOpacity(0.7)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      
      // Ajouter des médicaments au panier
      setState(() {
        _cartItems.addAll([
          {
            'medication': 'Metformine 850mg',
            'quantity': 1,
            'price': 1500,
            'requiresPrescription': true,
          },
          {
            'medication': 'Atorvastatine 20mg',
            'quantity': 1,
            'price': 3200,
            'requiresPrescription': true,
          },
        ]);
        _calculateCartTotal();
      });
    }
  }

  void _addToCart(Map<String, dynamic> medication) {
    if (medication['requiresPrescription'] == true) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Ordonnance requise',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Ce médicament nécessite une ordonnance médicale.',
            style: TextStyle(color: Colors.white.withOpacity(0.7)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final existingIndex = _cartItems.indexWhere(
      (item) => item['medication'] == medication['name']
    );
    
    if (existingIndex >= 0) {
      setState(() {
        _cartItems[existingIndex]['quantity']++;
      });
    } else {
      setState(() {
        _cartItems.add({
          'medication': medication['name'],
          'quantity': 1,
          'price': medication['price'],
          'requiresPrescription': medication['requiresPrescription'],
        });
      });
    }
    
    _calculateCartTotal();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${medication['name']} ajouté au panier'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _removeFromCart(int index) {
    setState(() {
      if (_cartItems[index]['quantity'] > 1) {
        _cartItems[index]['quantity']--;
      } else {
        _cartItems.removeAt(index);
      }
      _calculateCartTotal();
    });
  }

  void _calculateCartTotal() {
    double total = 0;
    for (var item in _cartItems) {
      total += item['price'] * item['quantity'];
    }
    setState(() {
      _cartTotal = total;
      _deliveryFee = _selectedPharmacy?['deliveryFee'] ?? 0.0;
    });
  }

  void _selectPharmacy(Map<String, dynamic> pharmacy) {
    setState(() {
      _selectedPharmacy = pharmacy;
      _deliveryFee = pharmacy['deliveryFee'];
    });
  }

  void _placeOrder() {
    if (_cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Votre panier est vide'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedPharmacy == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une pharmacie'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Simuler la commande
    final newOrder = {
      'id': 'ORD${DateTime.now().millisecondsSinceEpoch}',
      'patientName': 'Patient',
      'pharmacyName': _selectedPharmacy!['name'],
      'status': 'en_preparation',
      'statusText': 'En préparation',
      'items': List.from(_cartItems),
      'total': _cartTotal,
      'deliveryFee': _deliveryFee,
      'totalWithDelivery': _cartTotal + _deliveryFee,
      'deliveryAddress': 'Adresse de livraison',
      'estimatedDelivery': 'Dans 30 min',
      'orderTime': DateTime.now().toString(),
      'deliveryProgress': 0.1,
    };

    setState(() {
      _activeOrders.insert(0, newOrder);
      _cartItems.clear();
      _cartTotal = 0;
      _selectedTab = 2; // Aller à l'onglet Commandes
    });

    // Démarrer la simulation de livraison
    _startDeliverySimulation(newOrder['id']);
  }

  void _startDeliverySimulation(String orderId) {
    _deliveryTimer?.cancel();
    _deliveryTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      final orderIndex = _activeOrders.indexWhere((order) => order['id'] == orderId);
      if (orderIndex >= 0) {
        setState(() {
          _activeOrders[orderIndex]['deliveryProgress'] += 0.2;
          
          // Mettre à jour le statut
          if (_activeOrders[orderIndex]['deliveryProgress'] >= 1.0) {
            _activeOrders[orderIndex]['status'] = 'livre';
            _activeOrders[orderIndex]['statusText'] = 'Livré';
            timer.cancel();
          } else if (_activeOrders[orderIndex]['deliveryProgress'] >= 0.6) {
            _activeOrders[orderIndex]['status'] = 'en_livraison';
            _activeOrders[orderIndex]['statusText'] = 'En livraison';
          }
        });
      }
    });
  }

  void _showOrderDetail(Map<String, dynamic> order) {
    setState(() {
      _selectedOrder = order;
      _showOrderDetails = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E11),
      body: Stack(
        children: [
          // Fond animé
          _buildBackground(),
          
          // Scanner QR
          if (_showScanner) _buildQRScanner(),
          
          // Interface principale
          SafeArea(
            child: Column(
              children: [
                // App Bar
                _buildAppBar(),
                
                // Tabs
                _buildTabBar(),
                
                // Contenu
                Expanded(
                  child: _selectedTab == 0
                      ? _buildHomeTab()
                      : _selectedTab == 1
                          ? _buildCartTab()
                          : _buildOrdersTab(),
                ),
              ],
            ),
          ),
          
          // Détails de commande
          if (_showOrderDetails && _selectedOrder != null)
            _buildOrderDetails(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.5,
          colors: [
            const Color(0xFF1A2332).withOpacity(0.3),
            const Color(0xFF0B0E11),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Iconsax.arrow_left, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pharmacie Connectée',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Commandez vos médicaments en ligne',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Iconsax.scan_barcode, color: Colors.white),
            onPressed: _startScanning,
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    final tabs = ['Accueil', 'Panier', 'Commandes'];
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedTab == index
                      ? const Color(0xFF00D9FF).withOpacity(0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      color: _selectedTab == index
                          ? const Color(0xFF00D9FF)
                          : Colors.white.withOpacity(0.5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildQRScanner() {
  return Positioned.fill(
    child: Container(
      color: Colors.black,
      child: Column(
        children: [
          AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: _stopScanning,
            ),
            title: const Text(
              'Scanner une ordonnance',
              style: TextStyle(color: Colors.white),
            ),
          ),
          Expanded(
            child: MobileScanner(
              controller: _mobileScannerController ??= MobileScannerController(),
              onDetect: _onQRDetect,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.black.withOpacity(0.8),
            child: const Text(
              'Scannez le QR code de l\'ordonnance électronique',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section scan rapide
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00D9FF).withOpacity(0.1),
                  const Color(0xFF0099FF).withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF00D9FF).withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D9FF).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Iconsax.scan_barcode,
                    color: Color(0xFF00D9FF),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Scan d\'ordonnance',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Scannez une ordonnance pour ajouter automatiquement les médicaments',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Iconsax.arrow_right_3, color: Color(0xFF00D9FF)),
                  onPressed: _startScanning,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Médicaments populaires
          const Text(
            '💊 Médicaments populaires',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.85,
            children: List.generate(
              _popularMedications.length,
              (index) => _buildMedicationCard(_popularMedications[index], index),
            ),
          ),

          const SizedBox(height: 24),

          // Pharmacies partenaires
          const Text(
            '🏥 Pharmacies partenaires',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          Column(
            children: List.generate(
              _partnerPharmacies.length,
              (index) => _buildPharmacyCard(_partnerPharmacies[index], index),
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMedicationCard(Map<String, dynamic> medication, int index) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image/Emoji
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Center(
              child: Text(
                medication['image'],
                style: const TextStyle(fontSize: 40),
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medication['name'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  medication['description'],
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 11,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${medication['price']} FCFA',
                      style: const TextStyle(
                        color: Color(0xFF00D9FF),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (medication['requiresPrescription'])
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF3D71).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'ORD',
                          style: TextStyle(
                            color: Color(0xFFFF3D71),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => _addToCart(medication),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00D9FF).withOpacity(0.1),
                    foregroundColor: const Color(0xFF00D9FF),
                    minimumSize: const Size(double.infinity, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: const Color(0xFF00D9FF).withOpacity(0.3),
                      ),
                    ),
                  ),
                  child: const Text('Ajouter'),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.2);
  }

  Widget _buildPharmacyCard(Map<String, dynamic> pharmacy, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: pharmacy['open']
              ? const Color(0xFF10B981).withOpacity(0.3)
              : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          // Emoji pharmacie
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: pharmacy['open']
                  ? const Color(0xFF10B981).withOpacity(0.1)
                  : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                pharmacy['image'],
                style: const TextStyle(fontSize: 30),
              ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Infos pharmacie
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pharmacy['name'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!pharmacy['open'])
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF3D71).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'FERMÉ',
                          style: TextStyle(
                            color: Color(0xFFFF3D71),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  pharmacy['address'],
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Iconsax.star1, color: Color(0xFFF59E0B), size: 12),
                          const SizedBox(width: 4),
                          Text(
                            pharmacy['rating'].toString(),
                            style: const TextStyle(
                              color: Color(0xFFF59E0B),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00D9FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Iconsax.clock, color: Color(0xFF00D9FF), size: 12),
                          const SizedBox(width: 4),
                          Text(
                            pharmacy['deliveryTime'],
                            style: const TextStyle(
                              color: Color(0xFF00D9FF),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${pharmacy['distance']} km',
                        style: const TextStyle(
                          color: Color(0xFF10B981),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Sélection
          Column(
            children: [
              Text(
                '${pharmacy['deliveryFee']} FCFA',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Livraison',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: pharmacy['open']
                    ? () => _selectPharmacy(pharmacy)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedPharmacy?['id'] == pharmacy['id']
                      ? const Color(0xFF10B981)
                      : const Color(0xFF00D9FF).withOpacity(0.1),
                  foregroundColor: _selectedPharmacy?['id'] == pharmacy['id']
                      ? Colors.white
                      : const Color(0xFF00D9FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  _selectedPharmacy?['id'] == pharmacy['id']
                      ? 'Sélectionnée'
                      : 'Choisir',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.2);
  }

  Widget _buildCartTab() {
    return Column(
      children: [
        // Liste des articles
        Expanded(
          child: _cartItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Iconsax.shopping_cart,
                        color: Colors.white54,
                        size: 64,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Votre panier est vide',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Ajoutez des médicaments ou scannez une ordonnance',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => setState(() => _selectedTab = 0),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00D9FF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 16,
                          ),
                        ),
                        child: const Text('Parcourir les médicaments'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _cartItems.length,
                  itemBuilder: (context, index) {
                    return _buildCartItem(_cartItems[index], index);
                  },
                ),
        ),
        
        // Résumé et commande
        if (_cartItems.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sous-total',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                    Text(
                      '${_cartTotal} FCFA',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Frais de livraison',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                    Text(
                      '${_deliveryFee} FCFA',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const Divider(
                  color: Colors.white24,
                  height: 30,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_cartTotal + _deliveryFee} FCFA',
                      style: const TextStyle(
                        color: Color(0xFF00D9FF),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _placeOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00D9FF),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Iconsax.shopping_bag),
                      SizedBox(width: 10),
                      Text(
                        'Commander maintenant',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: item['requiresPrescription']
                  ? const Icon(Iconsax.document_text, color: Color(0xFFFF3D71))
                  : const Icon(Iconsax.health, color: Color(0xFF00D9FF)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['medication'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item['price']} FCFA × ${item['quantity']}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                '${item['price'] * item['quantity']} FCFA',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Iconsax.minus_cirlce, color: Colors.white54),
                    onPressed: () => _removeFromCart(index),
                  ),
                  Text(
                    '${item['quantity']}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  IconButton(
                    icon: const Icon(Iconsax.add_circle, color: Color(0xFF00D9FF)),
                    onPressed: () => _addToCart(_popularMedications.firstWhere(
                      (med) => med['name'] == item['medication'],
                      orElse: () => _popularMedications[0],
                    )),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersTab() {
    return Column(
      children: [
        // En-tête
        Container(
          padding: const EdgeInsets.all(20),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📦 Mes commandes',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Suivez vos commandes en temps réel',
                style: TextStyle(
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        ),
        
        // Liste des commandes
        Expanded(
          child: _activeOrders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Iconsax.box,
                        color: Colors.white54,
                        size: 64,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Aucune commande',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Vos commandes apparaîtront ici',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _activeOrders.length,
                  itemBuilder: (context, index) {
                    return _buildOrderCard(_activeOrders[index], index);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order, int index) {
    final statusColor = _getOrderStatusColor(order['status']);
    
    return GestureDetector(
      onTap: () => _showOrderDetail(order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.05),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Commande ${order['id']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order['statusText'],
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              order['pharmacyName'],
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Iconsax.clock, color: Colors.white54, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Livraison estimée: ${order['estimatedDelivery']}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Barre de progression
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progression',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                    Text(
                      '${(order['deliveryProgress'] * 100).toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: order['deliveryProgress'],
                  backgroundColor: Colors.white.withOpacity(0.1),
                  color: statusColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order['items'].length} article${order['items'].length > 1 ? 's' : ''}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
                Text(
                  '${order['totalWithDelivery']} FCFA',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.2),
    );
  }

  Color _getOrderStatusColor(String status) {
    switch (status) {
      case 'en_preparation':
        return const Color(0xFFF59E0B);
      case 'en_livraison':
        return const Color(0xFF00D9FF);
      case 'livre':
        return const Color(0xFF10B981);
      default:
        return Colors.white;
    }
  }

  Widget _buildOrderDetails() {
    if (_selectedOrder == null) return const SizedBox();
    
    final order = _selectedOrder!;
    final statusColor = _getOrderStatusColor(order['status']);
    
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.95),
        child: SafeArea(
          child: Column(
            children: [
              // En-tête
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Iconsax.arrow_left, color: Colors.white),
                      onPressed: () => setState(() => _showOrderDetails = false),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Commande ${order['id']}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order['pharmacyName'],
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        order['statusText'],
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Détails
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Info patient
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '👤 Patient',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildDetailRow('Nom', order['patientName']),
                            _buildDetailRow('Adresse', order['deliveryAddress']),
                            _buildDetailRow('Heure estimée', order['estimatedDelivery']),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Articles
                      const Text(
                        '📦 Articles commandés',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      ...List.generate(order['items'].length, (index) {
                        final item = order['items'][index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Icon(Iconsax.health, color: Colors.white54),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['medication'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${item['quantity']} × ${item['price']} FCFA',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${item['price'] * item['quantity']} FCFA',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      
                      const SizedBox(height: 20),
                      
                      // Total
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            _buildTotalRow('Sous-total', '${order['total']} FCFA'),
                            _buildTotalRow('Frais de livraison', '${order['deliveryFee']} FCFA'),
                            const Divider(color: Colors.white24),
                            _buildTotalRow(
                              'Total',
                              '${order['totalWithDelivery']} FCFA',
                              isTotal: true,
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Actions
                      if (order['status'] != 'livre')
                        ElevatedButton(
                          onPressed: () {
                            // TODO: Suivi en temps réel
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00D9FF),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Iconsax.map_1),
                              SizedBox(width: 10),
                              Text(
                                'Suivre la livraison en direct',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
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
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(isTotal ? 1 : 0.6),
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isTotal ? const Color(0xFF00D9FF) : Colors.white,
              fontSize: isTotal ? 20 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}