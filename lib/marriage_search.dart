import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MarriageSearchPage extends StatefulWidget {
  const MarriageSearchPage({super.key});

  @override
  State<MarriageSearchPage> createState() => _MarriageSearchPageState();
}

class _MarriageSearchPageState extends State<MarriageSearchPage> {
  final TextEditingController nidController = TextEditingController();
  final supabase = Supabase.instance.client;

  bool isLoading = false;
  Map<String, dynamic>? searchResult;
  String? errorMessage;

  Future<void> searchByNID() async {
    String nid = nidController.text.trim();

    if (nid.isEmpty) {
      setState(() {
        errorMessage = 'Please enter NID number';
        searchResult = null;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      searchResult = null;
    });

    try {
      final response = await supabase
          .from('marriage_registry')
          .select()
          .eq('nid_number', nid);

      if (response.isEmpty) {
        setState(() {
          errorMessage = 'No information found for this NID number';
        });
      } else {
        setState(() {
          searchResult = response[0];
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Search error: ${e.toString()}';
      });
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
        title: const Text('Search Marriage Information'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.credit_card,
                        size: 60,
                        color: Colors.deepPurple,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Enter NID Number',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: nidController,
                        keyboardType: TextInputType.number,
                        maxLength: 20,
                        decoration: InputDecoration(
                          labelText: 'NID Number',
                          hintText: 'Example: 1234567890',
                          prefixIcon: const Icon(Icons.numbers),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: isLoading ? null : searchByNID,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Search',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              if (errorMessage != null)
                Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (searchResult != null)
                Card(
                  elevation: 4,
                  color: Colors.green.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              searchResult!['marital_status'] == 'married'
                                  ? Icons.favorite
                                  : Icons.person,
                              size: 40,
                              color:
                                  searchResult!['marital_status'] == 'married'
                                  ? Colors.red
                                  : Colors.green,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                searchResult!['full_name'] ?? 'Name not found',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 30),

                        _buildInfoRow(
                          'NID Number',
                          searchResult!['nid_number'] ?? '---',
                        ),
                        _buildInfoRow(
                          'Father Name',
                          searchResult!['father_name'] ?? '---',
                        ),
                        _buildInfoRow(
                          'Mother Name',
                          searchResult!['mother_name'] ?? '---',
                        ),

                        const SizedBox(height: 15),

                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: searchResult!['marital_status'] == 'married'
                                ? Colors.red.withOpacity(0.1)
                                : Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Marital Status:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      searchResult!['marital_status'] ==
                                          'married'
                                      ? Colors.red
                                      : Colors.green,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  searchResult!['marital_status'] == 'married'
                                      ? 'Married'
                                      : 'Unmarried',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (searchResult!['marital_status'] == 'married') ...[
                          const SizedBox(height: 10),
                          _buildInfoRow(
                            'Spouse Name',
                            searchResult!['spouse_name'] ?? '---',
                          ),
                          _buildInfoRow(
                            'Marriage Date',
                            searchResult!['marriage_date'] ?? '---',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
