import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:file_picker/file_picker.dart';

class SecureMedicalMessagingPage extends StatefulWidget {
  final String? conversationId;
  final String? recipientId;
  final String? recipientName;
  
  const SecureMedicalMessagingPage({
    super.key,
    this.conversationId,
    this.recipientId,
    this.recipientName,
  });

  @override
  State<SecureMedicalMessagingPage> createState() => _SecureMedicalMessagingPageState();
}

class _SecureMedicalMessagingPageState extends State<SecureMedicalMessagingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _typingController;
  late Animation<double> _typingAnimation;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  
  bool _isTyping = false;
  bool _showEmojiPicker = false;
  bool _showAttachmentMenu = false;
  bool _isRecording = false;
  Timer? _typingTimer;
  Timer? _recordingTimer;
  int _recordingSeconds = 0;
  // ignore: unused_field
  String _searchQuery = '';
  
  // Conversations
  int _selectedConversation = 0;
  final List<Map<String, dynamic>> _conversations = [
    {
      'id': 'conv_001',
      'name': 'Dr. Aminata Sow',
      'role': 'Cardiologue',
      'lastMessage': 'Les résultats du labo sont prêts',
      'time': '14:30',
      'unread': 3,
      'avatar': '👩‍⚕️',
      'online': true,
      'verified': true,
      'category': 'Colleague',
    },
    {
      'id': 'conv_002',
      'name': 'Moussa Diallo',
      'role': 'Patient',
      'lastMessage': 'Merci docteur, je me sens mieux',
      'time': 'Hier',
      'unread': 0,
      'avatar': '👨',
      'online': false,
      'verified': true,
      'category': 'Patient',
    },
    {
      'id': 'conv_003',
      'name': 'Pharmacie du Plateau',
      'role': 'Pharmacie partenaire',
      'lastMessage': 'Commande ORD001 prête pour livraison',
      'time': '11:45',
      'unread': 1,
      'avatar': '🏥',
      'online': true,
      'verified': true,
      'category': 'Pharmacy',
    },
    {
      'id': 'conv_004',
      'name': 'Labo Médical Cotonou',
      'role': 'Laboratoire',
      'lastMessage': 'Résultats urgence: Glucose 180 mg/dL',
      'time': '10:20',
      'unread': 0,
      'avatar': '🔬',
      'online': true,
      'verified': true,
      'category': 'Lab',
    },
    {
      'id': 'conv_005',
      'name': 'Dr. Ibrahim Ndiaye',
      'role': 'Chirurgien',
      'lastMessage': 'Disponible pour consultation conjointe ?',
      'time': 'Hier',
      'unread': 0,
      'avatar': '👨‍⚕️',
      'online': false,
      'verified': true,
      'category': 'Colleague',
    },
    {
      'id': 'conv_006',
      'name': 'Clinique Espoir',
      'role': 'Établissement de santé',
      'lastMessage': 'Rapport mensuel décembre disponible',
      'time': '09/12',
      'unread': 0,
      'avatar': '🏨',
      'online': false,
      'verified': true,
      'category': 'Hospital',
    },
  ];
  
  // Messages
  final List<Map<String, dynamic>> _messages = [
    {
      'id': 'msg_001',
      'sender': 'Dr. Aminata Sow',
      'senderId': 'user_002',
      'content': 'Bonjour Dr. Moussa, j\'ai examiné les résultats du patient Diallo',
      'time': '14:30',
      'type': 'text',
      'status': 'read',
      'encrypted': true,
    },
    {
      'id': 'msg_002',
      'sender': 'Vous',
      'senderId': 'user_001',
      'content': 'Bonjour Dr. Sow, que pensez-vous des valeurs de glycémie ?',
      'time': '14:32',
      'type': 'text',
      'status': 'delivered',
      'encrypted': true,
    },
    {
      'id': 'msg_003',
      'sender': 'Dr. Aminata Sow',
      'senderId': 'user_002',
      'content': 'Glucose: 180 mg/dL - nécessite ajustement traitement',
      'time': '14:33',
      'type': 'text',
      'status': 'read',
      'encrypted': true,
      'urgent': true,
    },
    {
      'id': 'msg_004',
      'sender': 'Dr. Aminata Sow',
      'senderId': 'user_002',
      'content': 'document.pdf',
      'time': '14:34',
      'type': 'file',
      'fileType': 'pdf',
      'fileName': 'Rapport_laboratoire.pdf',
      'fileSize': '2.4 MB',
      'status': 'read',
      'encrypted': true,
    },
    {
      'id': 'msg_005',
      'sender': 'Vous',
      'senderId': 'user_001',
      'content': 'Je vais prescrire Metformine 850mg 2x/jour',
      'time': '14:35',
      'type': 'text',
      'status': 'read',
      'encrypted': true,
    },
    {
      'id': 'msg_006',
      'sender': 'Vous',
      'senderId': 'user_001',
      'content': 'Prescription envoyée au patient',
      'time': '14:36',
      'type': 'text',
      'status': 'delivered',
      'encrypted': true,
    },
    {
      'id': 'msg_007',
      'sender': 'Dr. Aminata Sow',
      'senderId': 'user_002',
      'content': 'Parfait. Surveillance glycémique recommandée dans 7 jours',
      'time': '14:37',
      'type': 'text',
      'status': 'read',
      'encrypted': true,
    },
  ];
  
  // Fichiers partagés
  final List<Map<String, dynamic>> _sharedFiles = [
    {
      'name': 'Rapport_laboratoire.pdf',
      'type': 'pdf',
      'size': '2.4 MB',
      'sender': 'Dr. Aminata Sow',
      'date': '13/12/2024',
      'encrypted': true,
    },
    {
      'name': 'ECG_patient.png',
      'type': 'image',
      'size': '1.8 MB',
      'sender': 'Vous',
      'date': '12/12/2024',
      'encrypted': true,
    },
    {
      'name': 'Ordonnance_diabete.pdf',
      'type': 'pdf',
      'size': '1.2 MB',
      'sender': 'Vous',
      'date': '11/12/2024',
      'encrypted': true,
    },
  ];
  
  // Contacts médicaux
  final List<Map<String, dynamic>> _medicalContacts = [
    {
      'id': 'contact_001',
      'name': 'Dr. Fatoumata Bamba',
      'specialty': 'Pédiatre',
      'hospital': 'Hôpital Mère-Enfant',
      'online': true,
      'verified': true,
      'lastSeen': 'À l\'instant',
    },
    {
      'id': 'contact_002',
      'name': 'Pr. Jean Koffi',
      'specialty': 'Chirurgien Général',
      'hospital': 'CHU Cotonou',
      'online': false,
      'verified': true,
      'lastSeen': 'Il y a 2h',
    },
    {
      'id': 'contact_003',
      'name': 'Dr. Mariam Diop',
      'specialty': 'Gynécologue',
      'hospital': 'Clinique des Fleurs',
      'online': true,
      'verified': true,
      'lastSeen': 'À l\'instant',
    },
    {
      'id': 'contact_004',
      'name': 'Dr. Samuel Agbé',
      'specialty': 'Radiologue',
      'hospital': 'Centre d\'Imagerie Médicale',
      'online': true,
      'verified': true,
      'lastSeen': 'Il y a 5min',
    },
  ];

  @override
  void initState() {
    super.initState();
    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    _typingAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _typingController, curve: Curves.easeInOut),
    );
    
    // Simuler l'arrivée de nouveaux messages
    _simulateIncomingMessages();
  }

  @override
  void dispose() {
    _typingController.dispose();
    _typingTimer?.cancel();
    _recordingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _simulateIncomingMessages() {
    Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted && _selectedConversation == 0) {
        setState(() {
          _messages.add({
            'id': 'msg_${DateTime.now().millisecondsSinceEpoch}',
            'sender': 'Dr. Aminata Sow',
            'senderId': 'user_002',
            'content': 'N\'oubliez pas la réunion demain à 10h',
            'time': 'Maintenant',
            'type': 'text',
            'status': 'delivered',
            'encrypted': true,
          });
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    
    final newMessage = {
      'id': 'msg_${DateTime.now().millisecondsSinceEpoch}',
      'sender': 'Vous',
      'senderId': 'user_001',
      'content': _messageController.text,
      'time': 'Maintenant',
      'type': 'text',
      'status': 'sending',
      'encrypted': true,
    };
    
    setState(() {
      _messages.add(newMessage);
      _messageController.clear();
      _isTyping = false;
    });
    
    _scrollToBottom();
    
    // Simuler l'envoi
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        final index = _messages.indexOf(newMessage);
        if (index != -1) {
          setState(() {
            _messages[index]['status'] = 'delivered';
          });
        }
      }
    });
    
    // Simuler une réponse
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _selectedConversation == 0) {
        setState(() {
          _messages.add({
            'id': 'msg_${DateTime.now().millisecondsSinceEpoch + 1}',
            'sender': 'Dr. Aminata Sow',
            'senderId': 'user_002',
            'content': 'Message reçu, je reviens vers vous',
            'time': 'Maintenant',
            'type': 'text',
            'status': 'delivered',
            'encrypted': true,
          });
        });
        _scrollToBottom();
      }
    });
  }

  void _startTyping() {
    if (!_isTyping) {
      setState(() => _isTyping = true);
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() => _isTyping = false);
        }
      });
    }
  }

  void _toggleEmojiPicker() {
    setState(() {
      _showEmojiPicker = !_showEmojiPicker;
      if (_showEmojiPicker) {
        _showAttachmentMenu = false;
        _focusNode.unfocus();
      }
    });
  }

  void _toggleAttachmentMenu() {
    setState(() {
      _showAttachmentMenu = !_showAttachmentMenu;
      if (_showAttachmentMenu) {
        _showEmojiPicker = false;
      }
    });
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _recordingSeconds = 0;
    });
    
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _recordingSeconds++);
      }
    });
  }

  void _stopRecording() {
    _recordingTimer?.cancel();
    setState(() => _isRecording = false);
    
    // Envoyer le message vocal
    final newMessage = {
      'id': 'voice_${DateTime.now().millisecondsSinceEpoch}',
      'sender': 'Vous',
      'senderId': 'user_001',
      'content': 'Message vocal',
      'time': 'Maintenant',
      'type': 'voice',
      'duration': _recordingSeconds,
      'status': 'sending',
      'encrypted': true,
    };
    
    setState(() => _messages.add(newMessage));
    _scrollToBottom();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
    );
    
    if (result != null && result.files.single.path != null) {
      final file = result.files.single;
      final newMessage = {
        'id': 'file_${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'Vous',
        'senderId': 'user_001',
        'content': file.name,
        'time': 'Maintenant',
        'type': 'file',
        'fileType': _getFileType(file.extension!),
        'fileName': file.name,
        'fileSize': '${(file.size / 1024 / 1024).toStringAsFixed(1)} MB',
        'status': 'sending',
        'encrypted': true,
      };
      
      setState(() {
        _messages.add(newMessage);
        _sharedFiles.insert(0, {
          'name': file.name,
          'type': _getFileType(file.extension!),
          'size': '${(file.size / 1024 / 1024).toStringAsFixed(1)} MB',
          'sender': 'Vous',
          'date': 'Aujourd\'hui',
          'encrypted': true,
        });
      });
      
      _scrollToBottom();
    }
  }

  String _getFileType(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'pdf';
      case 'jpg':
      case 'jpeg':
      case 'png':
        return 'image';
      case 'doc':
      case 'docx':
        return 'document';
      default:
        return 'file';
    }
  }

  void _createNewGroup() {
    // TODO: Créer un nouveau groupe
  }

  void _searchContacts() {
    // TODO: Rechercher des contacts
  }

  void _showSecurityInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(Iconsax.shield_tick, color: Color(0xFF10B981)),
            SizedBox(width: 12),
            Text(
              'Sécurité de la conversation',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cette conversation est entièrement sécurisée :',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            _buildSecurityFeature('Cryptage de bout en bout', Iconsax.lock),
            _buildSecurityFeature('Messages auto-destructibles', Iconsax.timer),
          _buildSecurityFeature('Signature numérique', Iconsax.edit), 
            _buildSecurityFeature('Conformité HIPAA/RGPD', Iconsax.verify),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityFeature(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF10B981), size: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E11),
      body: Row(
        children: [
          // Sidebar des conversations
          _buildConversationsSidebar(),
          
          // Zone de chat principale
          Expanded(
            child: Column(
              children: [
                // En-tête de conversation
                _buildChatHeader(),
                
                // Messages
                Expanded(
                  child: _buildMessagesList(),
                ),
                
                // Indicateur de saisie
                if (_isTyping) _buildTypingIndicator(),
                
                // Champ de saisie
                _buildMessageInput(),
                
                // Picker emoji
                if (_showEmojiPicker) _buildEmojiPicker(),
                
                // Menu pièces jointes
                if (_showAttachmentMenu) _buildAttachmentMenu(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationsSidebar() {
    return Container(
      width: 360,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        border: Border(
          right: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
      child: Column(
        children: [
          // En-tête sidebar
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Messages médicaux',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Iconsax.add_circle, color: Color(0xFF00D9FF)),
                      onPressed: _createNewGroup,
                    ),
                    IconButton(
                      icon: const Icon(Iconsax.search_normal, color: Colors.white),
                      onPressed: _searchContacts,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Barre de recherche
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    onChanged: (value) => setState(() => _searchQuery = value),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Rechercher une conversation...',
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                      icon: Icon(Iconsax.search_normal, color: Colors.white54),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Filtres
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Tous', 0),
                  _buildFilterChip('Patients', 1),
                  _buildFilterChip('Collègues', 2),
                  _buildFilterChip('Urgent', 3),
                  _buildFilterChip('Non lus', 4),
                ],
              ),
            ),
          ),
          
          // Liste des conversations
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(0),
              itemCount: _conversations.length,
              itemBuilder: (context, index) {
                return _buildConversationItem(_conversations[index], index);
              },
            ),
          ),
          
          // Contacts médicaux
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.05)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Contacts médicaux en ligne',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _medicalContacts.length,
                    itemBuilder: (context, index) {
                      final contact = _medicalContacts[index];
                      return _buildOnlineContact(contact, index);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: index == 0
            ? const Color(0xFF00D9FF).withOpacity(0.2)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: index == 0
              ? const Color(0xFF00D9FF).withOpacity(0.3)
              : Colors.white.withOpacity(0.1),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: index == 0 ? const Color(0xFF00D9FF) : Colors.white.withOpacity(0.7),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildConversationItem(Map<String, dynamic> conversation, int index) {
    final isSelected = _selectedConversation == index;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedConversation = index),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF00D9FF).withOpacity(0.1)
              : Colors.transparent,
          border: Border(
            bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      conversation['avatar'],
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                if (conversation['online'])
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                    ),
                  ),
                if (conversation['verified'])
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: const Icon(Iconsax.verify, size: 10, color: Colors.white),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(width: 12),
            
            // Informations
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation['name'],
                          style: TextStyle(
                            color: isSelected
                                ? const Color(0xFF00D9FF)
                                : Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        conversation['time'],
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    conversation['role'],
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    conversation['lastMessage'],
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            
            // Badge non lus
            if (conversation['unread'] > 0)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3D71),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    conversation['unread'].toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: -0.2),
    );
  }

  Widget _buildOnlineContact(Map<String, dynamic> contact, int index) {
    return Container(
      width: 60,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    contact['name'][0],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (contact['online'])
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            contact['name'].split(' ')[0],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            contact['specialty'],
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildChatHeader() {
    final conversation = _conversations[_selectedConversation];
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
      child: Row(
        children: [
          // Avatar et infos
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        conversation['avatar'],
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  if (conversation['online'])
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    conversation['role'],
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const Spacer(),
          
          // Actions
          Row(
            children: [
              IconButton(
                icon: const Icon(Iconsax.video, color: Colors.white),
                onPressed: () {
                  // TODO: Démarrer un appel vidéo
                },
              ),
              IconButton(
                icon: const Icon(Iconsax.call, color: Colors.white),
                onPressed: () {
                  // TODO: Démarrer un appel vocal
                },
              ),
              IconButton(
                icon: const Icon(Iconsax.shield_tick, color: Color(0xFF10B981)),
                onPressed: _showSecurityInfo,
              ),
              PopupMenuButton(
                icon: const Icon(Iconsax.more, color: Colors.white),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'details',
                    child: Text('Détails de la conversation'),
                  ),
                  const PopupMenuItem(
                    value: 'files',
                    child: Text('Fichiers partagés'),
                  ),
                  const PopupMenuItem(
                    value: 'mute',
                    child: Text('Désactiver les notifications'),
                  ),
                  const PopupMenuItem(
                    value: 'clear',
                    child: Text('Effacer l\'historique'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const NetworkImage(
            'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?q=80&w=1000',
          ),
          fit: BoxFit.cover,
          opacity: 0.05,
        ),
      ),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(20),
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          return _buildMessageBubble(_messages[index], index);
        },
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message, int index) {
    final isMe = message['sender'] == 'Vous';
    final isPreviousFromSameSender = index > 0 && 
        _messages[index - 1]['sender'] == message['sender'];
    final isNextFromSameSender = index < _messages.length - 1 && 
        _messages[index + 1]['sender'] == message['sender'];
    
    return Padding(
      padding: EdgeInsets.only(
        bottom: isNextFromSameSender ? 2.0 : 8.0,
        top: isPreviousFromSameSender ? 2.0 : 8.0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe && !isPreviousFromSameSender)
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '👩‍⚕️',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            )
          else if (!isMe)
            const SizedBox(width: 40),
          
          Expanded(
            child: Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isMe && !isPreviousFromSameSender)
                    Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 4),
                      child: Text(
                        message['sender'],
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  
                  // Bubble de message
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.6,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe
                          ? const Color(0xFF00D9FF).withOpacity(0.2)
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
                        bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
                      ),
                      border: Border.all(
                        color: isMe
                            ? const Color(0xFF00D9FF).withOpacity(0.3)
                            : Colors.white.withOpacity(0.1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (message['type'] == 'text')
                          Text(
                            message['content'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          )
                        else if (message['type'] == 'file')
                          _buildFileMessage(message)
                        else if (message['type'] == 'voice')
                          _buildVoiceMessage(message),
                        
                        const SizedBox(height: 4),
                        
                        // Infos du message
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              message['time'],
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 11,
                              ),
                            ),
                            if (isMe) ...[
                              const SizedBox(width: 6),
                              Icon(
                                _getMessageStatusIcon(message['status']),
                                size: 12,
                                color: _getMessageStatusColor(message['status']),
                              ),
                              if (message['encrypted'])
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Icon(
                                    Iconsax.lock,
                                    size: 10,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ).animate().scale(
                    begin: const Offset(0.9, 0.9),
                    curve: Curves.elasticOut,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileMessage(Map<String, dynamic> message) {
    final icon = _getFileIcon(message['fileType']);
    
    return GestureDetector(
      onTap: () {
        // TODO: Ouvrir le fichier
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF00D9FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Icon(icon, color: const Color(0xFF00D9FF), size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message['fileName'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    message['fileSize'],
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Iconsax.document_download, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceMessage(Map<String, dynamic> message) {
    return GestureDetector(
      onTap: () {
        // TODO: Jouer le message vocal
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF8B5CF6).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Iconsax.play_circle, color: Color(0xFF8B5CF6), size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Message vocal',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${message['duration']} secondes',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Iconsax.volume_high, color: Colors.white54, size: 20),
          ],
        ),
      ),
    );
  }

  IconData _getFileIcon(String fileType) {
    switch (fileType) {
      case 'pdf':
        return Iconsax.document_text;
      case 'image':
        return Iconsax.gallery;
      case 'document':
        return Iconsax.document;
      default:
        return Iconsax.document;
    }
  }

  IconData _getMessageStatusIcon(String status) {
    switch (status) {
      case 'sending':
        return Iconsax.clock;
      case 'delivered':
        return Iconsax.tick_circle;
      case 'read':
        return Iconsax.eye;
      default:
        return Iconsax.info_circle;
    }
  }

  Color _getMessageStatusColor(String status) {
    switch (status) {
      case 'sending':
        return const Color(0xFFF59E0B);
      case 'delivered':
        return const Color(0xFF00D9FF);
      case 'read':
        return const Color(0xFF10B981);
      default:
        return Colors.white54;
    }
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                '👩‍⚕️',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                ScaleTransition(
                  scale: _typingAnimation,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                ScaleTransition(
                  scale: _typingAnimation,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                ScaleTransition(
                  scale: _typingAnimation,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
      child: Row(
        children: [
          // Boutons d'action
          IconButton(
            icon: Icon(
              _showAttachmentMenu ? Iconsax.close_circle : Iconsax.add_circle,
              color: const Color(0xFF00D9FF),
            ),
            onPressed: _toggleAttachmentMenu,
          ),
          IconButton(
            icon: Icon(
              _showEmojiPicker ? Iconsax.close_circle : Iconsax.emoji_happy,
              color: const Color(0xFFF59E0B),
            ),
            onPressed: _toggleEmojiPicker,
          ),
          
          // Champ de saisie
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      focusNode: _focusNode,
                      onChanged: (value) => _startTyping(),
                      style: const TextStyle(color: Colors.white),
                      maxLines: null,
                      decoration: const InputDecoration(
                        hintText: 'Message sécurisé...',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onLongPressStart: (_) => _startRecording(),
                    onLongPressEnd: (_) => _stopRecording(),
                    child: Icon(
                      _isRecording ? Iconsax.microphone_slash : Iconsax.microphone,
                      color: _isRecording ? const Color(0xFFFF3D71) : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Bouton d'envoi
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00D9FF), Color(0xFF0099FF)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: IconButton(
              icon: const Icon(Iconsax.send_2, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiPicker() {
    final emojis = ['😀', '😷', '❤️', '💊', '🩺', '🏥', '📋', '🔬', '📈', '⚠️', '✅', '❌'];
    
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2332),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Column(
        children: [
          // Catégories
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildEmojiCategory('Fréquents', true),
                _buildEmojiCategory('Visages', false),
                _buildEmojiCategory('Santé', false),
                _buildEmojiCategory('Objets', false),
                _buildEmojiCategory('Symboles', false),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Grille d'emojis
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: emojis.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _messageController.text += emojis[index];
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        emojis[index],
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiCategory(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF00D9FF).withOpacity(0.2)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? const Color(0xFF00D9FF) : Colors.white,
        ),
      ),
    );
  }

  Widget _buildAttachmentMenu() {
    final attachments = [
      {'icon': Iconsax.gallery, 'label': 'Galerie', 'color': Color(0xFF00D9FF)},
      {'icon': Iconsax.camera, 'label': 'Caméra', 'color': Color(0xFF10B981)},
      {'icon': Iconsax.document, 'label': 'Document', 'color': Color(0xFFF59E0B)},
      {'icon': Iconsax.audio_square, 'label': 'Audio', 'color': Color(0xFF8B5CF6)},
      {'icon': Iconsax.location, 'label': 'Localisation', 'color': Color(0xFFFF3D71)},
      {'icon': Iconsax.document_upload, 'label': 'Fichier', 'color': Color(0xFF00D9FF)},
    ];
    
    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2332),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pièces jointes',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              itemCount: attachments.length,
              itemBuilder: (context, index) {
                return _buildAttachmentItem(attachments[index], index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentItem(Map<String, dynamic> attachment, int index) {
    return GestureDetector(
      onTap: () {
        if (attachment['label'] == 'Document' || attachment['label'] == 'Fichier') {
          _pickFile();
        }
        setState(() => _showAttachmentMenu = false);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: attachment['color'].withOpacity(0.2),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(attachment['icon'], color: attachment['color']),
            const SizedBox(height: 8),
            Text(
              attachment['label'],
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}