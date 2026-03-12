import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/api_client.dart';

class WriteReviewScreen extends StatefulWidget {
  final int vendorId;
  final int userId;

  const WriteReviewScreen({
    super.key,
    required this.vendorId,
    required this.userId,
  });

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  int _rating = 0;
  bool _isSubmitting = false;
  final TextEditingController _feedbackCtrl = TextEditingController();

  @override
  void dispose() {
    _feedbackCtrl.dispose();
    super.dispose();
  }

  // ---------------- SUBMIT REVIEW ----------------
  Future<void> _submitReview() async {
    if (_isSubmitting) return;

    if (widget.vendorId <= 0 || widget.userId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid vendor or user.")),
      );
      return;
    }

    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a rating.")),
      );
      return;
    }

    if (_feedbackCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please write your feedback.")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final response = await ApiClient.postJson(
        '/vendors/${widget.vendorId}/reviews',
        body: {
          "userId": widget.userId,
          "rating": _rating,
          "review": _feedbackCtrl.text.trim(),
        },
      );

      debugPrint("🔹 Review submitted: $response");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Review submitted successfully!")),
      );

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint("❌ Failed to submit review: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit review: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ---------------- RATING LABEL ----------------
  String get _ratingLabel {
    if (_rating == 0) return "";
    if (_rating <= 2) return "Poor";
    if (_rating == 3) return "Average";
    if (_rating == 4) return "Good";
    return "Excellent";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    Text(
                      "How was your experience with this vendor?",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildRating(),
                    const SizedBox(height: 32),
                    _buildFeedbackField(),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  // ---------------- APP BAR ----------------
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Color(0xFFF48525)),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              "Write a Review",
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline, color: Color(0xFFF48525)),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // ---------------- RATING ----------------
  Widget _buildRating() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final filled = index < _rating;
            return IconButton(
              iconSize: 44,
              onPressed: () => setState(() => _rating = index + 1),
              icon: Icon(
                filled ? Icons.star : Icons.star_border,
                color: filled ? const Color(0xFFF48525) : const Color(0xFFE8DACE),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        Text(
          _ratingLabel,
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFFF48525),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ---------------- FEEDBACK ----------------
  Widget _buildFeedbackField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Your Feedback",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _feedbackCtrl,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: "Write your experience here...",
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE8DACE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFF48525), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- SUBMIT BUTTON ----------------
  Widget _buildSubmitButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFFF8F7F5),
        border: Border(top: BorderSide(color: Color(0xFFE8DACE))),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF48525),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: _isSubmitting ? null : _submitReview,
        child: _isSubmitting
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    "Submit Review",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.send, color: Colors.white),
                ],
              ),
      ),
    );
  }
}
