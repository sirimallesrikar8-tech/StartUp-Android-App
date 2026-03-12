import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BookEventPage extends StatefulWidget {
  final String userEmail;
  final String vendor;

  const BookEventPage({
    super.key,
    required this.userEmail,
    required this.vendor,
  });

  @override
  State<BookEventPage> createState() => _BookEventPageState();
}

class _BookEventPageState extends State<BookEventPage> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final TextEditingController guestsController = TextEditingController();

  Future<void> _submitBooking() async {
    if (selectedDate == null ||
        selectedTime == null ||
        guestsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all details")),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("https://eventallinone-backend.onrender.com/api/events"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "eventName": widget.vendor,
          "date": selectedDate!.toIso8601String().split("T")[0],
          "time": "${selectedTime!.hour}:${selectedTime!.minute}",
          "availableSeats": int.parse(guestsController.text),
          "userEmail": widget.userEmail,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🎉 Booking Confirmed")),
        );
        Navigator.pop(context);
      } else {
        throw Exception("Booking failed");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        title: const Text("Book Event"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Vendor name
            Text(
              widget.vendor,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            /// Date picker
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(
                selectedDate == null
                    ? "Select Date"
                    : selectedDate!.toLocal().toString().split(" ")[0],
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2026),
                );
                if (date != null) {
                  setState(() => selectedDate = date);
                }
              },
            ),

            /// Time picker
            ListTile(
              leading: const Icon(Icons.access_time),
              title: Text(
                selectedTime == null
                    ? "Select Time"
                    : selectedTime!.format(context),
              ),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (time != null) {
                  setState(() => selectedTime = time);
                }
              },
            ),

            /// Guests
            TextField(
              controller: guestsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Number of Guests",
                border: OutlineInputBorder(),
              ),
            ),

            const Spacer(),

            /// Confirm button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitBooking,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: const Color(0xFFFF6F61),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  "Confirm Booking",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
