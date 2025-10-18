import 'package:flutter/material.dart';
import '../Theme/App_colors.dart';

class SOSPage extends StatefulWidget {
  const SOSPage({super.key});

  @override
  State<SOSPage> createState() => _SOSPageState();
}

class _SOSPageState extends State<SOSPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _relationshipController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  String _priority = 'Primary';
  bool _autoAlertEnabled = false;
  int _inactivityHours = 3;

  // Temporary local list to hold saved contacts
  final List<Map<String, String>> _contacts = [];

  // Save the contact to local list
  void _saveContact() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _contacts.add({
          'name': _nameController.text,
          'relationship': _relationshipController.text,
          'email': _emailController.text,
          'priority': _priority,
        });
        _nameController.clear();
        _relationshipController.clear();
        _emailController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Contact saved successfully!")),
      );
    }
  }

  void _editContact(int index) {
    final contact = _contacts[index];
    setState(() {
      _nameController.text = contact['name']!;
      _relationshipController.text = contact['relationship']!;
      _emailController.text = contact['email']!;
      _priority = contact['priority']!;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Edit the contact and save again.")),
    );
  }

  void _deleteContact(int index) {
    setState(() {
      _contacts.removeAt(index);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Contact deleted.")));
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      validator: (value) =>
          value == null || value.isEmpty ? "Please enter $label" : null,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.muted),
        filled: true,
        fillColor: AppColors.card,
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.primary600, width: 2.0),
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'SOS Settings',
          style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.card,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primary600),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Add Emergency Contact",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary600,
                ),
              ),
              const SizedBox(height: 16),
              _buildTextField("Name", _nameController),
              const SizedBox(height: 12),
              _buildTextField("Relationship", _relationshipController),
              const SizedBox(height: 12),
              _buildTextField(
                "Email",
                _emailController,
                type: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              // Priority Dropdown
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: InputDecoration(
                  labelText: "Priority",
                  labelStyle: const TextStyle(color: AppColors.muted),
                  filled: true,
                  fillColor: AppColors.card,
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: AppColors.primary600,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'Primary', child: Text('Primary')),
                  DropdownMenuItem(
                    value: 'Secondary',
                    child: Text('Secondary'),
                  ),
                ],
                onChanged: (val) => setState(() => _priority = val!),
              ),

              const SizedBox(height: 20),

              // Save Contact Button
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 40,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _saveContact,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text(
                    "Save Contact",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Saved Contacts List
              if (_contacts.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Saved Contacts",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _contacts.length,
                      itemBuilder: (context, index) {
                        final contact = _contacts[index];
                        return Card(
                          color: AppColors.card,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.contact_phone_rounded,
                              color: AppColors.primary600,
                            ),
                            title: Text(
                              contact['name']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.text,
                              ),
                            ),
                            subtitle: Text(
                              "${contact['relationship']} • ${contact['priority']}",
                              style: const TextStyle(color: AppColors.muted),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: AppColors.info,
                                  ),
                                  onPressed: () => _editContact(index),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: AppColors.danger,
                                  ),
                                  onPressed: () => _deleteContact(index),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                  ],
                ),

              // Auto SOS Alert Section (inside a border box)
              Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Auto SOS Alert",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      activeThumbColor: AppColors.primary600,
                      title: const Text(
                        "Enable auto alert on inactivity",
                        style: TextStyle(color: AppColors.text),
                      ),
                      value: _autoAlertEnabled,
                      onChanged: (val) =>
                          setState(() => _autoAlertEnabled = val),
                    ),
                    const SizedBox(height: 10),

                    // Inactivity Dropdown
                    DropdownButtonFormField<int>(
                      initialValue: _inactivityHours,
                      decoration: InputDecoration(
                        labelText: "Inactivity window (hours)",
                        labelStyle: const TextStyle(color: AppColors.muted),
                        filled: true,
                        fillColor: AppColors.bg,
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: AppColors.primary600,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: AppColors.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: [1, 2, 3, 4, 5]
                          .map(
                            (h) => DropdownMenuItem(
                              value: h,
                              child: Text("$h hours"),
                            ),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setState(() => _inactivityHours = val!),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "An alert will be sent after $_inactivityHours hours of inactivity.",
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
