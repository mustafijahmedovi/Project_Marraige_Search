import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MarriageRegisterPage extends StatefulWidget {
  const MarriageRegisterPage({super.key});

  @override
  State<MarriageRegisterPage> createState() => _MarriageRegisterPageState();
}

class _MarriageRegisterPageState extends State<MarriageRegisterPage> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController groomNidController = TextEditingController();
  final TextEditingController groomNameController = TextEditingController();
  final TextEditingController groomFatherController = TextEditingController();
  final TextEditingController groomMotherController = TextEditingController();

  final TextEditingController brideNidController = TextEditingController();
  final TextEditingController brideNameController = TextEditingController();
  final TextEditingController brideFatherController = TextEditingController();
  final TextEditingController brideMotherController = TextEditingController();

  final TextEditingController marriageDateController = TextEditingController();
  final TextEditingController witness1NameController = TextEditingController();
  final TextEditingController witness1NidController = TextEditingController();
  final TextEditingController witness2NameController = TextEditingController();
  final TextEditingController witness2NidController = TextEditingController();

  bool isLoading = false;

  Future<void> registerMarriage() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      final groomCheck = await supabase
          .from('marriage_registry')
          .select()
          .eq('nid_number', groomNidController.text.trim());

      if (groomCheck.isNotEmpty &&
          groomCheck[0]['marital_status'] == 'married') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Groom is already married!'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          isLoading = false;
        });
        return;
      }

      final brideCheck = await supabase
          .from('marriage_registry')
          .select()
          .eq('nid_number', brideNidController.text.trim());

      if (brideCheck.isNotEmpty &&
          brideCheck[0]['marital_status'] == 'married') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bride is already married!'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          isLoading = false;
        });
        return;
      }

      String certificateNo =
          'M-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch}';

      if (groomCheck.isEmpty) {
        await supabase.from('marriage_registry').insert({
          'nid_number': groomNidController.text.trim(),
          'full_name': groomNameController.text.trim(),
          'father_name': groomFatherController.text.trim(),
          'mother_name': groomMotherController.text.trim(),
          'marital_status': 'married',
          'spouse_name': brideNameController.text.trim(),
          'marriage_date': marriageDateController.text.trim(),
          'marriage_certificate_no': certificateNo,
        });
      } else {
        await supabase
            .from('marriage_registry')
            .update({
              'marital_status': 'married',
              'spouse_name': brideNameController.text.trim(),
              'marriage_date': marriageDateController.text.trim(),
              'marriage_certificate_no': certificateNo,
            })
            .eq('nid_number', groomNidController.text.trim());
      }

      if (brideCheck.isEmpty) {
        await supabase.from('marriage_registry').insert({
          'nid_number': brideNidController.text.trim(),
          'full_name': brideNameController.text.trim(),
          'father_name': brideFatherController.text.trim(),
          'mother_name': brideMotherController.text.trim(),
          'marital_status': 'married',
          'spouse_name': groomNameController.text.trim(),
          'marriage_date': marriageDateController.text.trim(),
          'marriage_certificate_no': certificateNo,
        });
      } else {
        await supabase
            .from('marriage_registry')
            .update({
              'marital_status': 'married',
              'spouse_name': groomNameController.text.trim(),
              'marriage_date': marriageDateController.text.trim(),
              'marriage_certificate_no': certificateNo,
            })
            .eq('nid_number', brideNidController.text.trim());
      }

      await supabase.from('marriage_applications').insert({
        'groom_nid': groomNidController.text.trim(),
        'groom_name': groomNameController.text.trim(),
        'bride_nid': brideNidController.text.trim(),
        'bride_name': brideNameController.text.trim(),
        'marriage_date': marriageDateController.text.trim(),
        'witness1_name': witness1NameController.text.trim(),
        'witness1_nid': witness1NidController.text.trim(),
        'witness2_name': witness2NameController.text.trim(),
        'witness2_nid': witness2NidController.text.trim(),
        'status': 'approved',
        'certificate_no': certificateNo,
      });

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Success!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 60, color: Colors.green),
                const SizedBox(height: 10),
                const Text('Marriage registration completed successfully!'),
                const SizedBox(height: 10),
                Text('Certificate No: $certificateNo'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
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
        title: const Text('New Marriage Registration'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      // KEY FIX: Added resizeToAvoidBottomInset
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          // KEY FIX: Added physics and padding
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSectionCard(
                        title: 'Groom Information',
                        icon: Icons.man,
                        color: Colors.blue,
                        children: [
                          _buildTextField(
                            groomNidController,
                            'NID Number',
                            Icons.numbers,
                          ),
                          _buildTextField(
                            groomNameController,
                            'Full Name',
                            Icons.person,
                          ),
                          _buildTextField(
                            groomFatherController,
                            'Father Name',
                            Icons.family_restroom,
                          ),
                          _buildTextField(
                            groomMotherController,
                            'Mother Name',
                            Icons.woman,
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      _buildSectionCard(
                        title: 'Bride Information',
                        icon: Icons.woman,
                        color: Colors.pink,
                        children: [
                          _buildTextField(
                            brideNidController,
                            'NID Number',
                            Icons.numbers,
                          ),
                          _buildTextField(
                            brideNameController,
                            'Full Name',
                            Icons.person,
                          ),
                          _buildTextField(
                            brideFatherController,
                            'Father Name',
                            Icons.family_restroom,
                          ),
                          _buildTextField(
                            brideMotherController,
                            'Mother Name',
                            Icons.woman,
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      _buildSectionCard(
                        title: 'Marriage Information',
                        icon: Icons.calendar_today,
                        color: Colors.orange,
                        children: [
                          TextFormField(
                            controller: marriageDateController,
                            decoration: const InputDecoration(
                              labelText: 'Marriage Date (YYYY-MM-DD)',
                              hintText: 'Example: 2024-01-15',
                              prefixIcon: Icon(Icons.date_range),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter marriage date';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),
                          _buildTextField(
                            witness1NameController,
                            'Witness 1 Name',
                            Icons.people,
                          ),
                          _buildTextField(
                            witness1NidController,
                            'Witness 1 NID',
                            Icons.numbers,
                          ),
                          const SizedBox(height: 10),
                          _buildTextField(
                            witness2NameController,
                            'Witness 2 Name',
                            Icons.people,
                          ),
                          _buildTextField(
                            witness2NidController,
                            'Witness 2 NID',
                            Icons.numbers,
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      ElevatedButton(
                        onPressed: registerMarriage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Complete Registration',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),

                      // KEY FIX: Added extra bottom space
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }
}
