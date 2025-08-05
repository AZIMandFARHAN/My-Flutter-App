import 'package:flutter/material.dart';
// Import your chatbot and consultancy screens
import 'chatbot_screen.dart';
import 'consultancy_screen.dart';
import 'consultancy_screen.dart';


class BMIResultScreen extends StatelessWidget {
  final double bmi;
  final int age;

  const BMIResultScreen({
    super.key,
    required this.bmi,
    required this.age,
  });

  String getBMICategory(double bmi) {
    if (bmi < 18.5) return "Underweight";
    if (bmi < 24.9) return "Normal";
    if (bmi < 29.9) return "Overweight";
    return "Obese";
  }

  Color getBMIColor(double bmi) {
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 24.9) return Colors.green;
    if (bmi < 29.9) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final String category = getBMICategory(bmi);
    final Color categoryColor = getBMIColor(bmi);
    final Size screenSize = MediaQuery.of(context).size;

    final bool needsSupport = category != "Normal"; // Show extra help

    return Scaffold(
      backgroundColor: Colors.lightBlueAccent,
      appBar: AppBar(
        title: const Text("BMI Result"),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                children: [
                  // BMI Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "BMI Categories:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text("• Underweight: BMI < 18.5", style: TextStyle(fontSize: 16)),
                        Text("• Normal: BMI 18.5 – 24.9", style: TextStyle(fontSize: 16)),
                        Text("• Overweight: BMI 25 – 29.9", style: TextStyle(fontSize: 16)),
                        Text("• Obese: BMI 30 or more", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // BMI Result
                  Container(
                    width: screenSize.width * 0.85,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/logo.jpg',
                          height: 100,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Your Age: $age years",
                          style: const TextStyle(fontSize: 22),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "BMI: ${bmi.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Category: $category",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            color: categoryColor,
                          ),
                        ),
                        const SizedBox(height: 30),

                        // 🔹 Extra Help Buttons if not "Normal"
                        if (needsSupport) ...[
                          const Divider(height: 20),
                          Text(
                            "Need help improving your health?",
                            style: TextStyle(fontSize: 18, color: Colors.black87),
                          ),
                          const SizedBox(height: 10),

                          // 🔹 Hire Consultant Button
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ConsultancyScreen()),
                              );
                            },
                            child: const Text(
                              "📞 Hire a Health Consultant",
                              style: TextStyle(fontSize: 16, color: Colors.deepPurple),
                            ),
                          ),

                          // 🔹 Chatbot Help Button
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ChatScreen()),
                              );
                            },
                            child: const Text(
                              "🤖 Help from Health AI Assistant",
                              style: TextStyle(fontSize: 16, color: Colors.teal),
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),

                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text("Back"),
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
    );
  }
}
