import 'package:flutter/material.dart';
import 'plan_payment_screen.dart';

class MembershipScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Membership',
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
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

          Container(
            color: Colors.black.withOpacity(0.4),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Choose Your Membership Plan',
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      bool isWide = constraints.maxWidth > 600;

                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildPlanCard(
                            context: context,
                            title: 'Free Plan',
                            description: '✔️ BMI Calculator\n✔️ Basic Health Tips',
                            price: '\$0',
                            width: isWide ? screenWidth * 0.4 : double.infinity,
                          ),
                          _buildPlanCard(
                            context: context,
                            title: 'Pro Plan',
                            description:
                            '✔️ All Free Features\n✔️ Monthly Reports\n✔️ Email Support',
                            price: '\$9.99',
                            width: isWide ? screenWidth * 0.4 : double.infinity,
                          ),
                          _buildPlanCard(
                            context: context,
                            title: 'Elite Plan',
                            description:
                            '✔️ All Pro Features\n✔️ 1-on-1 Consultation\n✔️ Custom Workouts',
                            price: '\$19.99',
                            width: isWide ? screenWidth * 0.85 : double.infinity,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 Updated Card Widget
  Widget _buildPlanCard({
    required BuildContext context,
    required String title,
    required String description,
    required String price,
    required double width,
  }) {
    return SizedBox(
      width: width,
      child: Card(
        color: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
              const SizedBox(height: 8),
              Text(description,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(
                'Price: $price',
                style: const TextStyle(
                    fontSize: 16,
                    color: Colors.green,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlanPaymentScreen(
                        planName: title,
                        description: description,
                        price: price,
                      ),
                    ),
                  );
                },
                child: const Text('Buy Now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
