import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';

class QuantumPaymentHub extends StatefulWidget {
  final double amount;
  final String serviceName;
  final String currency;
  final Map<String, dynamic>? patientData;
  final Map<String, dynamic>? appointmentData;

  const QuantumPaymentHub({
    super.key,
    required this.amount,
    required this.serviceName,
    this.currency = 'FCFA',
    this.patientData,
    this.appointmentData,
  });

  @override
  State<QuantumPaymentHub> createState() => _QuantumPaymentHubState();
}

class _QuantumPaymentHubState extends State<QuantumPaymentHub>
    with SingleTickerProviderStateMixin {
  // ========== ANIMATIONS ==========
  late AnimationController _quantumController;
  late Animation<double> _hologramAnimation;
  late Animation<double> _scanAnimation;
  final PageController _paymentPageController = PageController();
  final PageController _methodCarouselController = PageController(viewportFraction: 0.85);
  
  // ========== ÉTATS ==========
  PaymentPhase _phase = PaymentPhase.selection;
  PaymentMethodCategory _selectedCategory = PaymentMethodCategory.cards;
  int _selectedMethodIndex = 0;
  bool _isProcessing = false;
  double _blockchainProgress = 0.0;
  String _transactionId = '';
  String _aiVerificationStatus = 'Analyse IA en cours...';
  
  // ========== CONTRÔLEURS ==========
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _cardHolderController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _mobileNumberController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _cryptoAddressController = TextEditingController();
  
  // ========== DONNÉES GLOBALES ==========
  final Random _random = Random();
  List<double> _quantumParticles = [];
  Timer? _aiTimer;
  Timer? _blockchainTimer;
  
  // ========== MÉTHODES DE PAIEMENT PAR CATÉGORIE ==========
  
  // 💳 CARTES INTERNATIONALES
  final List<Map<String, dynamic>> _cardMethods = [
    {
      'id': 'visa_quantum',
      'name': 'VISA QUANTUM',
      'icon': Iconsax.card,
      'color': const Color(0xFF1A1F71),
      'neonColor': const Color(0xFF4D5DFB),
      'security': 'AES-256 + Tokenisation',
      'fee': '1.5%',
      'speed': 'Instantané',
      'global': true,
      'supportedCountries': ['Tous pays'],
    },
    {
      'id': 'mastercard_ai',
      'name': 'MASTERCARD AI',
      'icon': Iconsax.card_send,
      'color': const Color(0xFFEB001B),
      'neonColor': const Color(0xFFF79E1B),
      'security': '3D Secure 2.0',
      'fee': '1.8%',
      'speed': 'Instantané',
      'global': true,
    },
    {
      'id': 'amex_platinum',
      'name': 'AMEX PLATINUM',
      'icon': Iconsax.card_add,
      'color': const Color(0xFF2E77BC),
      'neonColor': const Color(0xFF4DA6FF),
      'security': 'Tokenisation dynamique',
      'fee': '2.2%',
      'speed': 'Instantané',
      'global': true,
    },
  ];
  
  // 📱 MOBILE MONEY AFRIQUE
  final List<Map<String, dynamic>> _mobileMoneyMethods = [
    {
      'id': 'orange_money_africa',
      'name': 'ORANGE MONEY',
      'icon': Iconsax.mobile,
      'color': const Color(0xFFFF6600),
      'neonColor': const Color(0xFFFF9900),
      'security': 'Biométrie + SMS OTP',
      'fee': '0.5%',
      'speed': '30s',
      'global': false,
      'supportedCountries': ['Sénégal', 'Côte d\'Ivoire', 'Mali', 'Burkina Faso', 'Guinée', 'Cameroun'],
      'maxAmount': 500000,
    },
    {
      'id': 'mtn_momo',
      'name': 'MTN MOMO',
      'icon': Iconsax.mobile,
      'color': const Color(0xFFFFCC00),
      'neonColor': const Color(0xFFFFF200),
      'security': 'PIN + USSD',
      'fee': '0.7%',
      'speed': '45s',
      'global': false,
      'supportedCountries': ['Ghana', 'Nigeria', 'Rwanda', 'Ouganda', 'Côte d\'Ivoire'],
      'maxAmount': 1000000,
    },
    {
      'id': 'wave_senegal',
      'name': 'WAVE SENEGAL',
      'icon': Iconsax.wifi,
      'color': const Color(0xFF00A859),
      'neonColor': const Color(0xFF00E676),
      'security': 'QR Code + PIN',
      'fee': '0%',
      'speed': '15s',
      'global': false,
      'supportedCountries': ['Sénégal', 'Côte d\'Ivoire'],
      'maxAmount': 2000000,
    },
    {
      'id': 'mpesa',
      'name': 'M-PESA',
      'icon': Iconsax.mobile,
      'color': const Color(0xFF00A859),
      'neonColor': const Color(0xFF33CC66),
      'security': 'SMS + PIN',
      'fee': '1.0%',
      'speed': '60s',
      'global': false,
      'supportedCountries': ['Kenya', 'Tanzanie', 'Rwanda', 'Ouganda'],
      'maxAmount': 1500000,
    },
    {
      'id': 'free_money',
      'name': 'FREE MONEY',
      'icon': Iconsax.mobile,
      'color': const Color(0xFF0066CC),
      'neonColor': const Color(0xFF3399FF),
      'security': 'USSD + PIN',
      'fee': '0.8%',
      'speed': '40s',
      'global': false,
      'supportedCountries': ['Sénégal', 'Mali'],
      'maxAmount': 300000,
    },
  ];
  
  // 🌐 PAIEMENTS INTERNATIONAUX
  final List<Map<String, dynamic>> _internationalMethods = [
    {
      'id': 'paypal_global',
      'name': 'PAYPAL GLOBAL',
      'icon': Iconsax.global,
      'color': const Color(0xFF003087),
      'neonColor': const Color(0xFF009CDE),
      'security': 'Cryptage 256-bit',
      'fee': '2.9% + 0.30',
      'speed': 'Instantané',
      'global': true,
      'supportedCurrencies': ['USD', 'EUR', 'GBP', 'CAD', 'AUD'],
    },
    {
      'id': 'stripe_enterprise',
      'name': 'STRIPE ENTERPRISE',
      'icon': Iconsax.card_pos,
      'color': const Color(0xFF6772E5),
      'neonColor': const Color(0xFF87BBFD),
      'security': 'PCI DSS Niveau 1',
      'fee': '2.9% + 0.30',
      'speed': 'Instantané',
      'global': true,
    },
    {
      'id': 'wise_borderless',
      'name': 'WISE BORDERLESS',
      'icon': Iconsax.global,
      'color': const Color(0xFF00B9FF),
      'neonColor': const Color(0xFF66E0FF),
      'security': '2FA + Biométrie',
      'fee': '0.5% - 1.5%',
      'speed': '1-2 jours',
      'global': true,
    },
    {
      'id': 'revolut_business',
      'name': 'REVOLUT BUSINESS',
      'icon': Iconsax.card_coin,
      'color': const Color(0xFF000000),
      'neonColor': const Color(0xFF00D6FF),
      'security': 'Cryptage militaire',
      'fee': '0.4% - 1.8%',
      'speed': 'Instantané',
      'global': true,
    },
  ];
  
  // ₿ CRYPTO & BLOCKCHAIN
  final List<Map<String, dynamic>> _cryptoMethods = [
    {
      'id': 'bitcoin_lightning',
      'name': 'BITCOIN LIGHTNING',
      'icon': Iconsax.bitcoin_card,
      'color': const Color(0xFFF7931A),
      'neonColor': const Color(0xFFFFB347),
      'security': 'Blockchain immuable',
      'fee': '0.1%',
      'speed': '10 minutes',
      'global': true,
      'network': 'Bitcoin Mainnet',
    },
    {
      'id': 'ethereum_defi',
      'name': 'ETHEREUM DeFi',
      'icon': Iconsax.box,
      'color': const Color(0xFF627EEA),
      'neonColor': const Color(0xFF8A9EFF),
      'security': 'Smart Contracts',
      'fee': '0.3%',
      'speed': '30 secondes',
      'global': true,
      'network': 'Ethereum Mainnet',
    },
    {
      'id': 'usdt_stablecoin',
      'name': 'USDT STABLECOIN',
      'icon': Iconsax.dollar_circle,
      'color': const Color(0xFF26A17B),
      'neonColor': const Color(0xFF4ACFB0),
      'security': '1:1 USD Backed',
      'fee': '0.2%',
      'speed': '5 secondes',
      'global': true,
      'network': 'Tron/ERC20',
    },
    {
      'id': 'binance_pay',
      'name': 'BINANCE PAY',
      'icon': Iconsax.chart,
      'color': const Color(0xFFF0B90B),
      'neonColor': const Color(0xFFFFD700),
      'security': 'CEX Custody',
      'fee': '0%',
      'speed': 'Instantané',
      'global': true,
    },
  ];
  
  // 🏦 TRANSFERTS BANCAIRES
  final List<Map<String, dynamic>> _bankTransferMethods = [
    {
      'id': 'swift_international',
      'name': 'SWIFT INTERNATIONAL',
      'icon': Iconsax.bank,
      'color': const Color(0xFF0057B8),
      'neonColor': const Color(0xFF00A9F4),
      'security': 'SWIFT gpi',
      'fee': '15-30 USD',
      'speed': '1-3 jours',
      'global': true,
    },
    {
      'id': 'sepa_europe',
      'name': 'SEPA EUROPE',
      'icon': Iconsax.money_send,
      'color': const Color(0xFF003399),
      'neonColor': const Color(0xFF3366CC),
      'security': 'SEPA Instant',
      'fee': '0-5 EUR',
      'speed': '10 secondes',
      'global': false,
      'region': 'Zone Euro',
    },
    {
      'id': 'ach_usa',
      'name': 'ACH USA',
      'icon': Iconsax.dollar_circle,
      'color': const Color(0xFF0F5FA6),
      'neonColor': const Color(0xFF3B8BEA),
      'security': 'NACHA Compliant',
      'fee': '0.5-1%',
      'speed': '1-2 jours',
      'global': false,
      'region': 'États-Unis',
    },
  ];
  
  // ========== CATÉGORIES ==========
  final List<Map<String, dynamic>> _categories = [
    {
      'id': PaymentMethodCategory.cards,
      'name': '💳 CARTES',
      'count': 3,
      'icon': Iconsax.card,
      'color': const Color(0xFF6A11CB),
    },
    {
      'id': PaymentMethodCategory.mobile,
      'name': '📱 MOBILE MONEY',
      'count': 5,
      'icon': Iconsax.mobile,
      'color': const Color(0xFFFF416C),
    },
    {
      'id': PaymentMethodCategory.international,
      'name': '🌐 INTERNATIONAL',
      'count': 4,
      'icon': Iconsax.global,
      'color': const Color(0xFF11998E),
    },
    {
      'id': PaymentMethodCategory.crypto,
      'name': '₿ CRYPTO',
      'count': 4,
      'icon': Iconsax.bitcoin_card,
      'color': const Color(0xFFF7971E),
    },
    {
      'id': PaymentMethodCategory.bank,
      'name': '🏦 BANQUE',
      'count': 3,
      'icon': Iconsax.bank,
      'color': const Color(0xFF0052D4),
    },
  ];
  
  // ========== SÉCURITÉ & IA ==========
  final List<Map<String, dynamic>> _securityLayers = [
    {
      'name': 'Cryptage AES-256-GCM',
      'status': 'ACTIF',
      'icon': Iconsax.lock,
      'color': const Color(0xFF00E676),
    },
    {
      'name': 'Blockchain Audit Trail',
      'status': 'ACTIF',
      'icon': Iconsax.shield_tick,
      'color': const Color(0xFF2979FF),
    },
    {
      'name': 'AI Fraud Detection',
      'status': 'ANALYSE',
      'icon': Iconsax.cpu,
      'color': const Color(0xFFFFD600),
    },
    {
      'name': '2FA + Biométrie',
      'status': 'ACTIF',
      'icon': Iconsax.finger_cricle,
      'color': const Color(0xFFFF3D71),
    },
    {
      'name': 'PCI DSS Niveau 1',
      'status': 'CERTIFIÉ',
      'icon': Iconsax.shield_security,
      'color': const Color(0xFF7B1FA2),
    },
  ];
  
  // ========== INITIALISATION ==========
  @override
  void initState() {
    super.initState();
    
    // Générer un ID de transaction
    _transactionId = 'TXN-${DateTime.now().millisecondsSinceEpoch}-${_random.nextInt(9999)}';
    
    _quantumController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    
    _hologramAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _quantumController, curve: Curves.easeInOut),
    );
    
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _quantumController, curve: Curves.linear),
    );
    
    // Initialiser les particules quantiques
    _quantumParticles = List.generate(100, (_) => _random.nextDouble() * 2 - 1);
    
    // Démarrer l'analyse IA
    _startAiAnalysis();
    
    // Animation automatique du carousel
    Timer.periodic(const Duration(seconds: 8), (timer) {
      if (_methodCarouselController.hasClients && _phase == PaymentPhase.selection) {
        final currentPage = _methodCarouselController.page?.round() ?? 0;
        final nextPage = (currentPage + 1) % _getCurrentMethods().length;
        _methodCarouselController.animateToPage(
          nextPage,
          duration: 800.ms,
          curve: Curves.easeInOut,
        );
      }
    });
  }
  
  @override
  void dispose() {
    _quantumController.dispose();
    _paymentPageController.dispose();
    _methodCarouselController.dispose();
    _aiTimer?.cancel();
    _blockchainTimer?.cancel();
    super.dispose();
  }
  
  // ========== MÉTHODES UTILITAIRES ==========
  
  List<Map<String, dynamic>> _getCurrentMethods() {
    switch (_selectedCategory) {
      case PaymentMethodCategory.cards:
        return _cardMethods;
      case PaymentMethodCategory.mobile:
        return _mobileMoneyMethods;
      case PaymentMethodCategory.international:
        return _internationalMethods;
      case PaymentMethodCategory.crypto:
        return _cryptoMethods;
      case PaymentMethodCategory.bank:
        return _bankTransferMethods;
    }
  }
  
  void _startAiAnalysis() {
    _aiTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) {
        setState(() {
          final statuses = [
            'Analyse comportementale...',
            'Vérification géographique...',
            'Scan anti-fraude...',
            'Validation cryptographique...',
            '✅ Transaction sécurisée',
          ];
          _aiVerificationStatus = statuses[_random.nextInt(statuses.length)];
        });
      }
    });
  }
  
  void _startBlockchainVerification() {
    _blockchainTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted) {
        setState(() {
          _blockchainProgress += 0.02;
          if (_blockchainProgress >= 1.0) {
            _blockchainProgress = 1.0;
            timer.cancel();
            _completeTransaction();
          }
        });
      }
    });
  }
  
  void _completeTransaction() {
    setState(() {
      _isProcessing = false;
      _phase = PaymentPhase.success;
    });
    
    // Enregistrer sur blockchain
    _saveToBlockchain();
    
    // Notifier l'utilisateur
    _showQuantumSuccess();
  }
  
  void _saveToBlockchain() {
    // Simulation d'enregistrement blockchain
    final blockchainHash = 'BLK-${_transactionId}-${DateTime.now().millisecondsSinceEpoch}';
    print('Transaction enregistrée sur blockchain: $blockchainHash');
  }
  
  void _showQuantumSuccess() {
    // Notification holographique
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF00E676).withOpacity(0.9),
        content: Row(
          children: [
            const Icon(Iconsax.shield_tick, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PAIEMENT QUANTUM RÉUSSI',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'ID: $_transactionId',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 5),
      ),
    );
  }
  
  void _processPayment() async {
    if (_isProcessing) return;
    
    setState(() {
      _isProcessing = true;
      _phase = PaymentPhase.processing;
      _blockchainProgress = 0.0;
    });
    
    // Simuler le traitement
    await Future.delayed(const Duration(seconds: 1));
    
    // Démarrer la vérification blockchain
    _startBlockchainVerification();
  }
  
  // ========== WIDGETS PERSONNALISÉS ==========
  
  Widget _buildQuantumBackground() {
    return Stack(
      children: [
        // Fond spatial
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1.8,
              colors: [
                const Color(0xFF0A0F2D).withOpacity(0.9),
                const Color(0xFF0A0A0A),
              ],
            ),
          ),
        ),
        
        // Réseau quantique
        CustomPaint(
          painter: _QuantumNetworkPainter(
            particles: _quantumParticles,
            time: _quantumController.value,
          ),
          size: Size.infinite,
        ),
        
        // Hologramme de sécurité
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _hologramAnimation,
            builder: (context, child) {
              return CustomPaint(
                painter: _SecurityHologramPainter(_hologramAnimation.value),
              );
            },
          ),
        ),
        
        // Effet de scan
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _scanAnimation,
            builder: (context, child) {
              return CustomPaint(
                painter: _QuantumScanPainter(_scanAnimation.value),
              );
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildQuantumHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            const Color(0xFF00E5FF).withOpacity(0.05),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo et titre
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF00E5FF),
                      Color(0xFF2979FF),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.card_coin,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'QUANTUM PAYMENT HUB',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    'Sécurité bancaire de niveau militaire',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          // Indicateur de sécurité
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00E676).withOpacity(0.3),
                  const Color(0xFF00E676).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00E676).withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00E676),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E676).withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                const Text(
                  'MAX SECURITY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCategorySelector() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category['id'];
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category['id'] as PaymentMethodCategory;
                _selectedMethodIndex = 0;
                _methodCarouselController.jumpToPage(0);
              });
            },
            child: AnimatedContainer(
              duration: 300.ms,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        colors: [
                          category['color']!.withOpacity(0.3),
                          category['color']!.withOpacity(0.1),
                        ],
                      )
                    : null,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? category['color']!.withOpacity(0.5)
                      : Colors.white.withOpacity(0.1),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    category['icon'] as IconData,
                    color: isSelected ? category['color'] : Colors.white.withOpacity(0.7),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category['name'] as String,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white.withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${category['count']} options',
                        style: TextStyle(
                          color: isSelected
                              ? category['color']!.withOpacity(0.8)
                              : Colors.white.withOpacity(0.5),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildMethodCarousel() {
    final methods = _getCurrentMethods();
    
    return SizedBox(
      height: 320,
      child: PageView.builder(
        controller: _methodCarouselController,
        onPageChanged: (index) {
          setState(() => _selectedMethodIndex = index);
        },
        itemCount: methods.length,
        itemBuilder: (context, index) {
          final method = methods[index];
          final isSelected = _selectedMethodIndex == index;
          
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _buildQuantumMethodCard(method, isSelected),
          );
        },
      ),
    );
  }
  
  Widget _buildQuantumMethodCard(Map<String, dynamic> method, bool isSelected) {
    final color = method['color'] as Color;
    final neonColor = method['neonColor'] as Color;
    
    return GestureDetector(
      onTap: () {
        final currentMethods = _getCurrentMethods();
        setState(() => _selectedMethodIndex = currentMethods.indexOf(method));
      },
      child: AnimatedContainer(
        duration: 400.ms,
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? [
                    color.withOpacity(0.3),
                    neonColor.withOpacity(0.1),
                  ]
                : [
                    Colors.white.withOpacity(0.05),
                    Colors.white.withOpacity(0.02),
                  ],
          ),
          border: Border.all(
            color: isSelected
                ? neonColor.withOpacity(0.5)
                : Colors.white.withOpacity(0.1),
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: neonColor.withOpacity(0.4),
                    blurRadius: 40,
                    spreadRadius: 5,
                  ),
                ]
              : [],
        ),
        child: Stack(
          children: [
            // Effet de brillance
            if (isSelected)
              Positioned(
                top: -100,
                right: -100,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        neonColor.withOpacity(0.3),
                        neonColor.withOpacity(0),
                      ],
                    ),
                  ),
                ),
              ),
            
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête de la méthode
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              color,
                              color.withOpacity(0.3),
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: color.withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          method['icon'] as IconData,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      
                      if (isSelected)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                neonColor.withOpacity(0.3),
                                neonColor.withOpacity(0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: neonColor.withOpacity(0.5)),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Iconsax.flash,
                                size: 14,
                                color: neonColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'SÉLECTIONNÉ',
                                style: TextStyle(
                                  color: neonColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Nom et détails
                  Text(
                    method['name'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Informations de sécurité
                  Row(
                    children: [
                      Icon(
                        Iconsax.shield_tick,
                        size: 16,
                        color: neonColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        method['security'] as String,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Frais et vitesse
                  Row(
                    children: [
                      _buildDetailChip('Frais: ${method['fee']}', neonColor),
                      const SizedBox(width: 12),
                      _buildDetailChip('Vitesse: ${method['speed']}', neonColor),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Pays/région supportés
                  if (method['supportedCountries'] != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🌍 Disponible dans:',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: (method['supportedCountries'] as List<String>)
                              .take(3)
                              .map((country) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: neonColor.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Text(
                                      country,
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  
                  const Spacer(),
                  
                  // Bouton de sélection
                  if (!isSelected)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            neonColor.withOpacity(0.3),
                            neonColor.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: neonColor.withOpacity(0.5)),
                      ),
                      child: Center(
                        child: Text(
                          'SÉLECTIONNER',
                          style: TextStyle(
                            color: neonColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDetailChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
  
  Widget _buildPaymentForm() {
    final method = _getCurrentMethods()[_selectedMethodIndex];
    
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.02),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 40,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'INFORMATIONS DE PAIEMENT',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Formulaire selon la méthode
          if (_selectedCategory == PaymentMethodCategory.cards)
            _buildCardForm(method)
          else if (_selectedCategory == PaymentMethodCategory.mobile)
            _buildMobileMoneyForm(method)
          else if (_selectedCategory == PaymentMethodCategory.crypto)
            _buildCryptoForm(method)
          else
            _buildGenericForm(method),
          
          const SizedBox(height: 32),
          
          // Couches de sécurité
          _buildSecurityLayers(),
        ],
      ),
    );
  }
  
  Widget _buildCardForm(Map<String, dynamic> method) {
    return Column(
      children: [
        // Numéro de carte
        _buildFormField(
          label: 'NUMÉRO DE CARTE',
          controller: _cardNumberController,
          prefixIcon: Iconsax.card,
          hintText: '1234 5678 9012 3456',
          maxLength: 19,
        ),
        
        const SizedBox(height: 20),
        
        Row(
          children: [
            Expanded(
              child: _buildFormField(
                label: 'TITULAIRE DE LA CARTE',
                controller: _cardHolderController,
                prefixIcon: Iconsax.profile_circle,
                hintText: 'JOHN DOE',
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _buildFormField(
                label: 'DATE D\'EXPIRATION',
                controller: _expiryController,
                prefixIcon: Iconsax.calendar,
                hintText: 'MM/AA',
                maxLength: 5,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _buildFormField(
                label: 'CVV',
                controller: _cvvController,
                prefixIcon: Iconsax.lock,
                hintText: '123',
                isSecure: true,
                maxLength: 3,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildMobileMoneyForm(Map<String, dynamic> method) {
    return Column(
      children: [
        _buildFormField(
          label: 'NUMÉRO DE TÉLÉPHONE',
          controller: _mobileNumberController,
          prefixIcon: Iconsax.mobile,
          hintText: '77 123 45 67',
          keyboardType: TextInputType.phone,
        ),
        
        const SizedBox(height: 20),
        
        _buildFormField(
          label: 'CODE PIN',
          controller: _pinController,
          prefixIcon: Iconsax.lock,
          hintText: '••••',
          isSecure: true,
          maxLength: 4,
        ),
        
        const SizedBox(height: 20),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                method['color']!.withOpacity(0.1),
                method['color']!.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: method['color']!.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Iconsax.info_circle, color: method['color']),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Un SMS de confirmation sera envoyé à ce numéro pour valider la transaction.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildCryptoForm(Map<String, dynamic> method) {
    return Column(
      children: [
        _buildFormField(
          label: 'ADRESSE ${method['name'].toString().split(' ').first}',
          controller: _cryptoAddressController,
          prefixIcon: Iconsax.wallet,
          hintText: '0x742d35Cc6634C0532925a3b844Bc9e...',
        ),
        
        const SizedBox(height: 20),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFF7931A).withOpacity(0.1),
                const Color(0xFF627EEA).withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF7931A).withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Iconsax.shield_tick, color: method['color']),
                  const SizedBox(width: 12),
                  Text(
                    'TRANSACTION BLOCKCHAIN',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '• Réseau: ${method['network'] ?? 'Mainnet'}\n'
                '• Frais: ${method['fee']}\n'
                '• Confirmation: 12 blocs\n'
                '• Immutable & Transparent',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildGenericForm(Map<String, dynamic> method) {
    return Column(
      children: [
        _buildFormField(
          label: 'ADRESSE EMAIL',
          controller: _cardHolderController,
          prefixIcon: Iconsax.sms,
          hintText: 'email@exemple.com',
          keyboardType: TextInputType.emailAddress,
        ),
        
        const SizedBox(height: 20),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                method['color']!.withOpacity(0.1),
                method['color']!.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: method['color']!.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Iconsax.global, color: method['color']),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REDIRECTION VERS ${method['name'].toString().split(' ').first}',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Vous serez redirigé vers la plateforme sécurisée pour finaliser le paiement.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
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
  
  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    required IconData prefixIcon,
    String hintText = '',
    bool isSecure = false,
    int maxLength = 100,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.08),
                Colors.white.withOpacity(0.04),
              ],
            ),
            border: Border.all(
              color: controller.text.isNotEmpty
                  ? const Color(0xFF00E5FF).withOpacity(0.3)
                  : Colors.white.withOpacity(0.1),
              width: controller.text.isNotEmpty ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.1),
                      Colors.white.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
                child: Icon(
                  prefixIcon,
                  color: const Color(0xFF00E5FF).withOpacity(0.7),
                  size: 20,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: isSecure,
                  maxLength: maxLength,
                  keyboardType: keyboardType,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    hintText: hintText,
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  cursorColor: const Color(0xFF00E5FF),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildSecurityLayers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '🔒 COUCHES DE SÉCURITÉ ACTIVÉES',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        
        const SizedBox(height: 16),
        
        ..._securityLayers.map((layer) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: layer['color']!.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  layer['icon'] as IconData,
                  color: layer['color'],
                  size: 20,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    layer['name'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: layer['color']!.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: layer['color']!.withOpacity(0.3)),
                  ),
                  child: Text(
                    layer['status'] as String,
                    style: TextStyle(
                      color: layer['color'],
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
  
  Widget _buildProcessingScreen() {
  return Container(
    padding: const EdgeInsets.all(40),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Animation quantique
        Stack(
          alignment: Alignment.center,
          children: [
            // Orb quantique
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF00E5FF).withOpacity(0.8),
                    const Color(0xFF00E5FF).withOpacity(0),
                  ],
                ),
              ),
            ).animate(
              onPlay: (controller) => controller.repeat(reverse: true),
            ).scale(
              duration: 2000.ms,
              begin: const Offset(0.8, 0.8),  // ✅ CORRIGÉ
              end: const Offset(1.2, 1.2),    // ✅ CORRIGÉ
            ),
            
            // Icône centrale
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF00E5FF),
                    Color(0xFF2979FF),
                  ],
                ),
                boxShadow: [  // ✅ CORRIGÉ - Retiré 'const'
                  BoxShadow(
                    color: const Color(0xFF00E5FF).withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Iconsax.shield_tick,
                color: Colors.white,
                size: 36,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 40),
        
        // Statut IA
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFD600).withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(
                Iconsax.cpu,
                color: Color(0xFFFFD600),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ANALYSE IA EN TEMPS RÉEL',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _aiVerificationStatus,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 30),
        
        // Progression blockchain
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'VERIFICATION BLOCKCHAIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(_blockchainProgress * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Color(0xFF00E676),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: Colors.white.withOpacity(0.1),
              ),
              child: AnimatedFractionallySizedBox(
                duration: 100.ms,
                alignment: Alignment.centerLeft,
                widthFactor: _blockchainProgress,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00E676),
                        Color(0xFF76FF03),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 30),
        
        // ID de transaction
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.05),
                Colors.white.withOpacity(0.02),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              const Text(
                'ID DE TRANSACTION',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _transactionId,
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
    }
  
  Widget _buildSuccessScreen() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animation de succès
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF00E676),
                  Color(0xFF76FF03),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00E676).withOpacity(0.5),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: const Icon(
              Iconsax.tick_circle,
              color: Colors.white,
              size: 60,
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .scale(
                duration: 2000.ms,
                curve: Curves.easeInOut,
              )
              .then()
              .shake(),
          
          const SizedBox(height: 40),
          
          // Message de succès
          const Text(
            'PAIEMENT QUANTUM RÉUSSI !',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 20),
          
          Text(
            '${widget.amount} ${widget.currency}',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF00E676),
              letterSpacing: 2,
            ),
          ),
          
          const SizedBox(height: 10),
          
          Text(
            widget.serviceName,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Détails de transaction
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.white.withOpacity(0.02),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Column(
              children: [
                const Text(
                  'RÉCAPITULATIF DE TRANSACTION',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                
                const SizedBox(height: 20),
                
                _buildTransactionDetail('ID Transaction', _transactionId),
                _buildTransactionDetail('Méthode', _getCurrentMethods()[_selectedMethodIndex]['name'] as String),
                _buildTransactionDetail('Date', DateTime.now().toString().split('.')[0]),
                _buildTransactionDetail('Statut Blockchain', 'CONFIRMÉ'),
                _buildTransactionDetail('Hash', '0x${_random.nextInt(999999).toString().padLeft(6, '0')}...'),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Boutons d'action
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'RETOUR À L\'ACCUEIL',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 1,
                  ),
                ),
              ),
              
              const SizedBox(width: 20),
              
              OutlinedButton(
                onPressed: () {
                  // TODO: Générer reçu PDF
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: Color(0xFF00E5FF),
                    width: 2,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'TÉLÉCHARGER REÇU',
                  style: TextStyle(
                    color: Color(0xFF00E5FF),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildTransactionDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Arrière-plan quantique
          _buildQuantumBackground(),
          
          // Contenu principal
          PageView(
            controller: _paymentPageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              // Écran 1: Sélection
              _buildSelectionScreen(),
              
              // Écran 2: Traitement
              _buildProcessingScreen(),
              
              // Écran 3: Succès
              _buildSuccessScreen(),
            ],
          ),
          
          // Header
          Positioned.fill(
            child: Column(
              children: [
                _buildQuantumHeader(),
                if (_phase == PaymentPhase.selection) _buildCategorySelector(),
              ],
            ),
          ),
        ],
      ),
      
      // Bouton de paiement flottant
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _phase == PaymentPhase.selection
          ? Container(
              margin: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _quantumController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: 1 + _quantumController.value * 0.05,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: _processPayment,
                              child: Container(
                                height: 70,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00E5FF),
                                      Color(0xFF2979FF),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF00E5FF).withOpacity(0.4),
                                      blurRadius: 30,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Iconsax.lock_1,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        'PAIEMENT QUANTUM SÉCURISÉ',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '${widget.amount} ${widget.currency}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
  
  Widget _buildSelectionScreen() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 180), // Espace pour le header
          
          // Montant
          Center(
            child: Column(
              children: [
                Text(
                  'MONTANT À PAYER',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.6),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                ShaderMask(
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      colors: [
                        Color(0xFF00E5FF),
                        Color(0xFF2979FF),
                      ],
                    ).createShader(bounds);
                  },
                  child: Text(
                    '${widget.amount} ${widget.currency}',
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.serviceName,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Carousel des méthodes
          _buildMethodCarousel(),
          
          const SizedBox(height: 20),
          
          // Indicateurs
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _getCurrentMethods().length,
              (index) => Container(
                width: _selectedMethodIndex == index ? 24 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: _selectedMethodIndex == index
                      ? _getCurrentMethods()[index]['neonColor']!.withOpacity(0.8)
                      : Colors.white.withOpacity(0.3),
                  boxShadow: _selectedMethodIndex == index
                      ? [
                          BoxShadow(
                            color: _getCurrentMethods()[index]['neonColor']!.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ]
                      : [],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Formulaire
          _buildPaymentForm(),
          
          const SizedBox(height: 150), // Espace pour le bouton flottant
        ],
      ),
    );
  }
}

// ========== ÉNUMÉRATIONS ==========
enum PaymentPhase {
  selection,
  processing,
  success,
}

enum PaymentMethodCategory {
  cards,
  mobile,
  international,
  crypto,
  bank,
}

// ========== CUSTOM PAINTERS ==========

class _QuantumNetworkPainter extends CustomPainter {
  final List<double> particles;
  final double time;

  _QuantumNetworkPainter({required this.particles, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.03)
      ..strokeWidth = 1;

    // Points quantiques
    for (int i = 0; i < particles.length; i += 2) {
      final x = (particles[i] + time) % 1 * size.width;
      final y = (particles[i + 1] + time * 0.5) % 1 * size.height;
      
      canvas.drawCircle(
        Offset(x, y),
        2,
        paint..color = const Color(0xFF00E5FF).withOpacity(0.1),
      );
    }

    // Réseau de connexions
    for (int i = 0; i < particles.length; i += 4) {
      for (int j = i + 4; j < particles.length; j += 4) {
        final x1 = (particles[i] + time) % 1 * size.width;
        final y1 = (particles[i + 1] + time * 0.5) % 1 * size.height;
        final x2 = (particles[j] + time) % 1 * size.width;
        final y2 = (particles[j + 1] + time * 0.5) % 1 * size.height;
        
        final distance = sqrt(pow(x2 - x1, 2) + pow(y2 - y1, 2));
        if (distance < 150) {
          canvas.drawLine(
            Offset(x1, y1),
            Offset(x2, y2),
            paint..color = const Color(0xFF00E5FF).withOpacity(0.02),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QuantumNetworkPainter oldDelegate) => true;
}

class _SecurityHologramPainter extends CustomPainter {
  final double progress;

  _SecurityHologramPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    // CORRECTION : Calcul direct des angles en radians
    final startAngle = progress * 2 * pi; // En radians (0 à 2π)
    const endAngle = 2 * pi; // 2π radians (360°)
    
    try {
      final gradient = ui.Gradient.sweep(
        Offset(size.width / 2, size.height / 2), // centre
        [
          Colors.transparent,
          const Color(0xFF00E5FF).withOpacity(0.05),
          Colors.transparent,
          const Color(0xFF2979FF).withOpacity(0.05),
          Colors.transparent,
        ],
        [0.0, 0.25, 0.5, 0.75, 1.0],
        TileMode.clamp,
        startAngle, // double (radians)
        endAngle,   // double (radians)
      );

      final paint = Paint()
        ..shader = gradient
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width / 2,
        paint,
      );
    } catch (e) {
      // Fallback si Gradient.sweep échoue
      final paint = Paint()
        ..color = const Color(0xFF00E5FF).withOpacity(0.1 * progress)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width / 2 * progress,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SecurityHologramPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

class _QuantumScanPainter extends CustomPainter {
  final double scanPosition;

  _QuantumScanPainter(this.scanPosition);

  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      colors: [
        const Color(0xFF00E5FF).withOpacity(0),
        const Color(0xFF00E5FF).withOpacity(0.1),
        const Color(0xFF00E5FF).withOpacity(0),
      ],
    );

    final scanLine = Rect.fromLTRB(
      0,
      size.height * scanPosition - 100,
      size.width,
      size.height * scanPosition + 100,
    );

    final scanPaint = Paint()
      ..shader = gradient.createShader(scanLine)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    canvas.drawRect(scanLine, scanPaint);
  }

  @override
  bool shouldRepaint(_QuantumScanPainter oldDelegate) =>
      scanPosition != oldDelegate.scanPosition;
}