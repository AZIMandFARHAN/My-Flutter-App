import 'package:flutter/material.dart';
import 'package:my_app/screens/bmi_result_screen.dart';

class BMICalculatorScreen extends StatefulWidget {
  const BMICalculatorScreen({super.key});

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen> {
  final TextEditingController ageController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightFeetController = TextEditingController();

  // ✅ Input Validation Method
  bool validateInputs() {
    String ageText = ageController.text.trim();
    String weightText = weightController.text.trim();
    String heightText = heightFeetController.text.trim();

    if (ageText.isEmpty || weightText.isEmpty || heightText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All fields are required')),
      );
      return false;
    }

    final int? age = int.tryParse(ageText);
    final double? weight = double.tryParse(weightText);
    final double? heightFeet = double.tryParse(heightText);

    if (age == null || age < 5 || age > 120) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid age between 5 and 120')),
      );
      return false;
    }

    if (weight == null || weight < 10 || weight > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter weight between 10kg and 300kg')),
      );
      return false;
    }

    if (heightFeet == null || heightFeet < 1 || heightFeet > 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter height between 1 and 8 feet')),
      );
      return false;
    }

    return true;
  }

  // ✅ Main BMI Calculation Logic
  void calculateBMI() {
    if (!validateInputs()) return;

    final int age = int.parse(ageController.text);
    final double weight = double.parse(weightController.text);
    final double heightFeet = double.parse(heightFeetController.text);

    final double heightMeters = heightFeet * 0.3048;
    final double bmi = weight / (heightMeters * heightMeters);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BMIResultScreen(bmi: bmi, age: age),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("BMI Calculator"),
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Image.asset('assets/images/bkg.png', height: 200),
                  const SizedBox(height: 10),
                  const Text(
                    'The BMI (Body Mass Index) calculator helps you assess if your weight is healthy for your height. Enter your age, weight, and height to calculate your BMI.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: ageController,
                          decoration: const InputDecoration(labelText: 'Age (years)'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: weightController,
                          decoration: const InputDecoration(labelText: 'Weight (kg)'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: heightFeetController,
                          decoration: const InputDecoration(labelText: 'Height (feet)'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: calculateBMI,
                          child: const Text('Calculate BMI'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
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
    );
  }
}
