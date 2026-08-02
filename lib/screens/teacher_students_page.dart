import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_widgets.dart';

/// Allows a class teacher to view and manage (approve/reject) the students
/// registered in their assigned class + section.
class TeacherStudentsPage extends StatefulWidget {
  final String teacherName;
  final String className;
  final String section;

  const TeacherStudentsPage({
    super.key,
    required this.teacherName,
    required this.className,
    required this.section,
  });

  @override
  State<TeacherStudentsPage> createState() => _TeacherStudentsPageState();
}

class _TeacherStudentsPageState extends State<TeacherStudentsPage> {
  /// Student documents stored as maps so the list can be updated locally
  /// after approve/reject without re-fetching the entire roster.
  List<Map<String, dynamic>> _students = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      debugPrint(
          '[TeacherStudents] 🔍 FETCH users where role=student, className=${widget.className}, section=${widget.section}...');
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'student')
          .where('className', isEqualTo: widget.className)
          .where('section', isEqualTo: widget.section)
          .get();
      if (!mounted) return;
      debugPrint(
          '[TeacherStudents] ✅ FETCH students delivered ${snapshot.docs.length} student(s).');
      setState(() {
        _students = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Error loading students';
      });
    }
  }

  /// Updates the status in Firestore and reflects the change locally so the
  /// UI doesn't need to re-fetch the whole roster for a single action.
  Future<void> _updateStatus(
      BuildContext context, String uid, String status, String studentName) async {
    // Optimistically update the local list.
    final index = _students.indexWhere((s) => s['id'] == uid);
    if (index != -1) {
      setState(() => _students[index]['status'] = status);
    }

    try {
      debugPrint('[TeacherStudents] ✏️ UPDATE users/$uid { status: $status } (student=$studentName, class=${widget.className}-${widget.section})...');
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'status': status});
      debugPrint('[TeacherStudents] ✅ UPDATE users/$uid completed (status=$status).');

      if (!mounted) return;
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$studentName $status successfully',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: status == 'approved'
              ? const Color(0xFF22C55E)
              : AppColors.accentPink,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    } catch (e) {
      // Revert the optimistic update on failure.
      await _load();
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to update status',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: AppColors.accentPink,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with back button
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: AppColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'My Class Students',
                            style: GoogleFonts.poppins(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Class ${widget.className}-${widget.section}',
                            style: GoogleFonts.poppins(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.buttonGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.teacherName.split(' ').first,
                        style: GoogleFonts.poppins(
                          color: AppColors.onGradient,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.textPrimary,
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              style: GoogleFonts.poppins(color: AppColors.accentPink),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                setState(() => _loading = true);
                _load();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.poppins(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_students.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.people_outlined,
              size: 64,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No students in this class yet',
              style: GoogleFonts.poppins(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _students.length,
        itemBuilder: (context, index) {
          final data = _students[index];
          final uid = data['id'] as String? ?? '';
          final name = data['name'] as String? ?? 'Unknown';
          final studentId = data['studentId'] as String? ?? '';
          final status = data['status'] as String? ?? 'pending';

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: AppColors.buttonGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: GoogleFonts.poppins(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.poppins(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'ID: $studentId',
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: status == 'approved'
                              ? const Color(0xFF22C55E).withValues(alpha: 0.2)
                              : status == 'rejected'
                                  ? AppColors.accentPink.withValues(alpha: 0.2)
                                  : AppColors.primaryPurple
                                      .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: GoogleFonts.poppins(
                            color: status == 'approved'
                                ? const Color(0xFF22C55E)
                                : status == 'rejected'
                                    ? AppColors.accentPink
                                    : AppColors.primaryPurple,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (status == 'pending') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _updateStatus(
                              context,
                              uid,
                              'approved',
                              name,
                            ),
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF22C55E),
                                    Color(0xFF16A34A),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Approve',
                                style: GoogleFonts.poppins(
                                  color: AppColors.onGradient,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _updateStatus(
                              context,
                              uid,
                              'rejected',
                              name,
                            ),
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.accentPink
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.accentPink
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Reject',
                                style: GoogleFonts.poppins(
                                  color: AppColors.accentPink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

