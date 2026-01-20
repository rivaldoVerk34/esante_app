import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MedicalRecordsPage extends StatefulWidget {
  const MedicalRecordsPage({super.key});

  @override
  State<MedicalRecordsPage> createState() => _MedicalRecordsPageState();
}

class _MedicalRecordsPageState extends State<MedicalRecordsPage> {
  String _selectedFilter = 'tous';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _patients = [
    {
      'id': '1',
      'name': 'Moussa Diallo',
      'age': 35,
      'gender': 'Homme',
      'bloodType': 'O+',
      'lastVisit': '2024-12-10',
      'diagnosis': 'Hypertension artérielle',
      'doctor': 'Dr. Jean Dupont',
      'avatarColor': Colors.blue,
      'isCritical': false,
    },
    {
      'id': '2',
      'name': 'Aminata Sow',
      'age': 28,
      'gender': 'Femme',
      'bloodType': 'A+',
      'lastVisit': '2024-12-08',
      'diagnosis': 'Suivi grossesse - 6ème mois',
      'doctor': 'Dr. Marie Ndiaye',
      'avatarColor': Colors.pink,
      'isCritical': false,
    },
    {
      'id': '3',
      'name': 'Ibrahima Ndiaye',
      'age': 45,
      'gender': 'Homme',
      'bloodType': 'B+',
      'lastVisit': '2024-12-05',
      'diagnosis': 'Diabète type 2',
      'doctor': 'Dr. Jean Dupont',
      'avatarColor': Colors.green,
      'isCritical': true,
    },
    {
      'id': '4',
      'name': 'Fatou Diop',
      'age': 62,
      'gender': 'Femme',
      'bloodType': 'AB+',
      'lastVisit': '2024-12-01',
      'diagnosis': 'Arthrose genou droit',
      'doctor': 'Dr. Paul Diarra',
      'avatarColor': Colors.purple,
      'isCritical': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dossiers médicaux'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addNewPatient,
          ),
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSearchBar(),
            const SizedBox(height: 20),
            _buildStatsSection(),
            const SizedBox(height: 24),
            _buildQuickFilters(),
            const SizedBox(height: 24),
            _buildPatientsList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewPatient,
        backgroundColor: const Color(0xFF0A7E8B),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Rechercher un patient...',
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Patients',
            value: _patients.length.toString(),
            icon: Icons.people,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'Consultations',
            value: '24',
            icon: Icons.medical_services,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'Urgences',
            value: '3',
            icon: Icons.warning,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              if (title == 'Urgences' && value != '0')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFilters() {
    const filters = [
      {'label': 'Tous', 'value': 'tous', 'icon': Icons.all_inclusive},
      {'label': 'Urgences', 'value': 'urgences', 'icon': Icons.warning},
      {'label': 'Chroniques', 'value': 'chroniques', 'icon': Icons.timeline},
      {'label': 'Consultations', 'value': 'consultations', 'icon': Icons.medical_services},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter['value'].toString();
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Row(
                children: [
                  Icon(
                    filter['icon'] as IconData,
                    size: 16,
                    color: isSelected ? Colors.white : Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(filter['label'].toString()),
                ],
              ),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _selectedFilter = filter['value'].toString();
                });
              },
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFF0A7E8B),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              side: BorderSide(
                color: isSelected ? const Color(0xFF0A7E8B) : Colors.grey[300]!,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPatientsList() {
    final filteredPatients = _patients.where((patient) {
      final searchQuery = _searchController.text.toLowerCase();
      if (searchQuery.isNotEmpty) {
        return patient['name'].toString().toLowerCase().contains(searchQuery) ||
            patient['diagnosis'].toString().toLowerCase().contains(searchQuery);
      }

      if (_selectedFilter == 'urgences') {
        return patient['isCritical'] == true;
      }

      if (_selectedFilter == 'chroniques') {
        final diagnosis = patient['diagnosis'].toString();
        return diagnosis.contains('Diabète') || diagnosis.contains('Hypertension');
      }

      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Patients (${filteredPatients.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Trier par date ▼',
                style: TextStyle(
                  color: Color(0xFF0A7E8B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...filteredPatients.map(_buildPatientCard),
      ],
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> patient) {
    final String lastVisit = patient['lastVisit'].toString();
    final String diagnosis = patient['diagnosis'].toString();
    final String doctor = patient['doctor'].toString();
    final bool isCritical = patient['isCritical'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: () => _viewPatientDetails(patient),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: patient['avatarColor'] as Color,
                          child: Text(
                            patient['name'].toString().substring(0, 1),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patient['name'].toString(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${patient['age']} ans • ${patient['gender']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (isCritical)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.warning, size: 14, color: Colors.red),
                            SizedBox(width: 4),
                            Text(
                              'Urgent',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildInfoChip(
                      icon: Icons.bloodtype,
                      label: patient['bloodType'].toString(),
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      icon: Icons.calendar_today,
                      label: 'Dernière visite: $lastVisit',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Diagnostic principal',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        diagnosis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Médecin traitant: $doctor',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewPatientDetails(patient),
                        icon: const Icon(Icons.visibility, size: 18),
                        label: const Text('Voir dossier'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF0A7E8B)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _addConsultation(patient),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Nouvelle consultation'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A7E8B),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  void _addNewPatient() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouveau patient'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: 'Nom complet'),
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(labelText: 'Âge'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _viewPatientDetails(Map<String, dynamic> patient) {
    context.go('/patient/${patient['id']}');
  }

  void _addConsultation(Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle consultation'),
        content: const Text('Créer une nouvelle consultation pour ce patient ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrer les dossiers'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.date_range),
              title: Text('Par date'),
              subtitle: Text('Aujourd\'hui, Cette semaine, Ce mois'),
            ),
            ListTile(
              leading: Icon(Icons.medical_services),
              title: Text('Par spécialité'),
              subtitle: Text('Généraliste, Pédiatrie, Cardiologie...'),
            ),
            ListTile(
              leading: Icon(Icons.warning),
              title: Text('Par urgence'),
              subtitle: Text('Urgent, Normal, Planifié'),
            ),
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
}
