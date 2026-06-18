import 'package:flutter/material.dart';

class DoctorDashboardPage extends StatefulWidget {
  final Map<String, dynamic> user;

  const DoctorDashboardPage({super.key, required this.user});

  @override
  State<DoctorDashboardPage> createState() => _DoctorDashboardPageState();
}

class _DoctorDashboardPageState extends State<DoctorDashboardPage> {
  String get doctorName =>
      "Dr. ${widget.user["firstName"]} ${widget.user["lastName"]}";

  String get specialization =>
      widget.user["doctorInfo"]?["specialization"] ?? "Doctor";

  int totalPatients = 24;
  int newPatientsThisMonth = 3;

  int lowAdherenceCount = 4;
  String alertPatientName = "Raza Siddiqui";
  int missedDoses = 6;
  int adherencePercentage = 42;

  List<Map<String, dynamic>> patients = [
    {
      "name": "Sara Khan",
      "conditions": "Diabetes · Asthma",
      "medications": 3,
      "adherence": 87,
      "lastDose": "9:00 AM today",
    },

    {
      "name": "Raza Siddiqui",
      "conditions": "Hypertension",
      "medications": 2,
      "adherence": 42,
      "lastDose": "3 days ago",
    },

    {
      "name": "Nadia Qureshi",
      "conditions": "Thyroid",
      "medications": 1,
      "adherence": 95,
      "lastDose": "8:00 AM today",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F8F8),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 20),

              const Text(
                "Patient Overview",
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),

              const SizedBox(height: 16),

              _buildStatsRow(),

              const SizedBox(height: 14),

              _buildAlertCard(),

              const SizedBox(height: 22),

              _buildPatientsHeader(),

              const SizedBox(height: 12),

              _buildSearchBar(),

              const SizedBox(height: 14),

              ...patients.map((patient) => _buildPatientCard(patient)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$doctorName · $specialization",
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
              ),
            ],
          ),
        ),

        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none),
        ),

        CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xffE8E4FF),
          child: Text(
            "${widget.user["firstName"][0]}${widget.user["lastName"][0]}"
                .toUpperCase(),
            style: const TextStyle(
              color: Color(0xff6C63FF),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            icon: Icons.people_outline,
            title: "My patients",
            value: totalPatients.toString(),
            subtitle: "$newPatientsThisMonth added this month",
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _statCard(
            icon: Icons.warning_amber_rounded,
            title: "Low adherence",
            value: lowAdherenceCount.toString(),
            subtitle: "Need follow-up",
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xffF1EFEA),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey.shade700),

              const SizedBox(width: 6),

              Text(title, style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
          ),

          Text(
            subtitle,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard() {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xffF6F0E2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffD8C8A4)),
      ),

      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xff8A6E2F)),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alertPatientName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),

                Text(
                  "Adherence dropped to $adherencePercentage% — missed $missedDoses doses this week",
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),

          TextButton(
            onPressed: () {},
            child: const Text(
              "Review",
              style: TextStyle(
                color: Color(0xff7E67D8),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientsHeader() {
    return Row(
      children: [
        const Text(
          "Patients",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),

        const Spacer(),

        TextButton(
          onPressed: () {},
          child: Text(
            "See all $totalPatients",
            style: const TextStyle(
              color: Color(0xff8D7BE7),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 50,

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),

      child: const TextField(
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(Icons.search),
          hintText: "Search patients...",
        ),
      ),
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> patient) {
    final adherence = patient["adherence"] as int;

    final bool good = adherence >= 70;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: good
                    ? const Color(0xffDFF5EC)
                    : const Color(0xffF7E7D4),

                child: Text(
                  patient["name"].split(" ").map((e) => e[0]).take(2).join(),
                  style: TextStyle(
                    color: good ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient["name"],
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    Text(
                      "${patient["conditions"]} • ${patient["medications"]} medications",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: adherence / 100,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(20),
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(
                    good ? Colors.green : Colors.red,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Text(
                "$adherence%",
                style: TextStyle(
                  color: good ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Text(
                  "Last dose: ${patient["lastDose"]}",
                  style: const TextStyle(color: Colors.black54),
                ),
              ),

              TextButton(
                onPressed: () {},
                child: const Text(
                  "Prescribe",
                  style: TextStyle(
                    color: Color(0xff8D7BE7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
