import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ConsultancyScreen extends StatefulWidget {
  const ConsultancyScreen({super.key});

  @override
  State<ConsultancyScreen> createState() => _ConsultancyScreenState();
}

class _ConsultancyScreenState extends State<ConsultancyScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  String selectedCategory = 'Normal';
  String? bmiReplyMessage;

  final List<String> bmiCategories = [
    'Underweight',
    'Normal',
    'Overweight',
    'Obese'
  ];

  final Map<String, String> replies = {
    'Underweight': '''
You are underweight. 
🟢 Try to increase your calorie intake by eating nutrient-dense foods like nuts, dairy, rice, and healthy fats.
💪 Include strength training exercises 3–4 times a week to build lean muscle mass.
🥗 Recommended Diet: Peanut butter, whole milk, eggs, bananas, rice, and protein shakes.''',

    'Normal': '''
You are in a healthy BMI range — well done!
✅ Keep maintaining a balanced lifestyle with proper nutrition and consistent activity.
🏃‍♂️ Recommended Exercise: 30 minutes of walking, yoga, or cycling daily to stay fit.
🥗 Recommended Diet: Whole grains, lean proteins, fruits, and plenty of water.''',

    'Overweight': '''
You are slightly overweight.
🔄 Focus on portion control and avoid high-sugar, processed foods.
🏋️‍♂️ Recommended Exercise: Start with brisk walking, light jogging, or home workouts for 30–45 minutes, 5 days/week.
🥗 Recommended Diet: Leafy vegetables, oats, fruits, grilled chicken/fish, and lots of water.''',

    'Obese': '''
You fall in the obese range.
🚨 It's important to follow a structured plan with medical guidance.
🏃‍♀️ Start with low-impact exercises like walking, swimming, or cycling for 20–30 minutes/day and gradually increase intensity.
🥗 Recommended Diet: Focus on fiber-rich vegetables, low-carb meals, lean protein, and avoid sugar and fried items.
📋 Consider consulting a certified nutritionist for a personalized plan.''',
  };

  Future<void> _submitConsultation() async {
    final email = emailController.text.trim();
    final message = messageController.text.trim();

    if (email.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields')),
      );
      return;
    }

    final String categoryBeforeClear = selectedCategory;

    try {
      await FirebaseFirestore.instance.collection('consultations').add({
        'email': email,
        'category': selectedCategory,
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Consultation request submitted successfully!')),
      );

      emailController.clear();
      messageController.clear();

      setState(() {
        selectedCategory = 'Normal';
        bmiReplyMessage = null;
      });

      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        bmiReplyMessage = replies[categoryBeforeClear];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Health Consultation',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header Section
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.blue.shade800.withOpacity(0.8),
                      Colors.blue.shade600.withOpacity(0.4),
                    ],
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.only(top: kToolbarHeight + 30),
                  child: Column(
                    children: [
                      Icon(
                        Icons.medical_services,
                        size: 48,
                        color: Colors.white,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Professional Health Consultation',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

              // Form Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Get Personalized Advice',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.blue,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        const Divider(height: 1, thickness: 1),
                        const SizedBox(height: 24),

                        TextFormField(
                          controller: emailController,
                          decoration: InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: const Icon(Icons.email, color: Colors.blue),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.blue),
                            ),
                            filled: true,
                            fillColor: Colors.blue.shade50,
                            labelStyle: const TextStyle(color: Colors.blue),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 20),

                        TextFormField(
                          controller: messageController,
                          decoration: InputDecoration(
                            labelText: 'Your Health Message',
                            prefixIcon: const Icon(Icons.message, color: Colors.blue),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.blue),
                            ),
                            filled: true,
                            fillColor: Colors.blue.shade50,
                            labelStyle: const TextStyle(color: Colors.blue),
                          ),
                          maxLines: 4,
                        ),

                        const SizedBox(height: 20),

                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'BMI Category',
                            prefixIcon: const Icon(Icons.category, color: Colors.blue),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.blue),
                            ),
                            filled: true,
                            fillColor: Colors.blue.shade50,
                            labelStyle: const TextStyle(color: Colors.blue),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedCategory,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down, color: Colors.blue),
                              items: bmiCategories
                                  .map((category) => DropdownMenuItem(
                                value: category,
                                child: Text(
                                  category,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.blue,
                                  ),
                                ),
                              ))
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    selectedCategory = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        ElevatedButton(
                          onPressed: _submitConsultation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                          child: const Text(
                            'REQUEST NOW',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Advice Card
              if (bmiReplyMessage != null)
                Padding(
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    bottom: 40,
                  ),
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blue.shade100, width: 2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.medical_information,
                                  color: Colors.blue, size: 28),
                              const SizedBox(width: 10),
                              const Text(
                                'Professional Health Advice',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            bmiReplyMessage!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}