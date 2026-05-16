import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MarriageListPage extends StatefulWidget {
  const MarriageListPage({super.key});

  @override
  State<MarriageListPage> createState() => _MarriageListPageState();
}

class _MarriageListPageState extends State<MarriageListPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> marriages = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMarriages();
  }

  Future<void> fetchMarriages() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await supabase
          .from('marriage_applications')
          .select()
          .order('application_date', ascending: false);

      setState(() {
        marriages = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      print('Error: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Marriage List'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : marriages.isEmpty
          ? const Center(child: Text('No marriage registrations found'))
          : ListView.builder(
              itemCount: marriages.length,
              padding: const EdgeInsets.all(10),
              itemBuilder: (context, index) {
                final marriage = marriages[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    leading: const Icon(Icons.favorite, color: Colors.red),
                    title: Text(
                      '${marriage['groom_name']} ❤️ ${marriage['bride_name']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Date: ${marriage['marriage_date']}'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow(
                              'Certificate No',
                              marriage['certificate_no'] ?? '---',
                            ),
                            _buildDetailRow('Groom NID', marriage['groom_nid']),
                            _buildDetailRow('Bride NID', marriage['bride_nid']),
                            _buildDetailRow(
                              'Witness 1',
                              '${marriage['witness1_name']} (${marriage['witness1_nid']})',
                            ),
                            _buildDetailRow(
                              'Witness 2',
                              '${marriage['witness2_name']} (${marriage['witness2_nid']})',
                            ),
                            _buildDetailRow(
                              'Registration Date',
                              marriage['application_date']?.toString().split(
                                    ' ',
                                  )[0] ??
                                  '---',
                            ),
                            const Divider(),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: marriage['status'] == 'approved'
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Status:'),
                                  Text(
                                    marriage['status'] == 'approved'
                                        ? 'Approved'
                                        : 'Pending',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: marriage['status'] == 'approved'
                                          ? Colors.green
                                          : Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
