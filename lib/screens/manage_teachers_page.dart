import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_widgets.dart';
import 'teacher_students_page.dart';

class ManageTeachersPage extends StatefulWidget {
  const ManageTeachersPage({super.key});

  @override
  State<ManageTeachersPage> createState() => _ManageTeachersPageState();
}

class _ManageTeachersPageState extends State<ManageTeachersPage> {
  List<Map<String, dynamic>> _teachers = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      debugPrint('[ManageTeachers] 🔍 FETCH users where role=teacher...');
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'teacher')
          .orderBy('createdAt', descending: true)
          .get();
      if (!mounted) return;
      debugPrint(
        '[ManageTeachers] ✅ FETCH teachers delivered ${snapshot.docs.length} teacher(s).',
      );
      setState(() {
        _teachers = snapshot.docs.map((doc) {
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
        _error = 'Error loading teachers';
      });
    }
  }

  Future<void> _addTeacher(BuildContext context) async {
    final idController = TextEditingController();
    final nameController = TextEditingController();
    final passwordController = TextEditingController();
    final classController = TextEditingController();
    final sectionController = TextEditingController();
    final subjectController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? selectedClass;
    String? selectedSection;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassContainer(
          borderRadius: 28,
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Teacher',
                    style: GoogleFonts.poppins(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AuthTextField(
                    controller: nameController,
                    label: 'Teacher Name',
                    hint: 'Full name',
                    prefixIcon: Icons.person_outlined,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: idController,
                    label: 'Teacher ID',
                    hint: 'e.g. TCH001',
                    prefixIcon: Icons.badge_outlined,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Teacher ID is required'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: passwordController,
                    label: 'Password',
                    hint: 'At least 6 characters',
                    prefixIcon: Icons.lock_outlined,
                    obscureText: true,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password is required';
                      if (v.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: GlassDropdownField(
                          label: 'Assigned Class',
                          value: selectedClass,
                          hint: 'Select class',
                          prefixIcon: Icons.school_outlined,
                          options: AppConfig.classOptions,
                          onChanged: (value) => selectedClass = value,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassDropdownField(
                          label: 'Section',
                          value: selectedSection,
                          hint: 'Select section',
                          prefixIcon: Icons.grid_view_outlined,
                          options: AppConfig.sectionOptions,
                          onChanged: (value) => selectedSection = value,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: subjectController,
                    label: 'Subject',
                    hint: 'e.g. Mathematics',
                    prefixIcon: Icons.menu_book_outlined,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Subject is required'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(ctx, false),
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (formKey.currentState!.validate()) {
                              Navigator.pop(ctx, true);
                            }
                          },
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: AppColors.buttonGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Add Teacher',
                              style: GoogleFonts.poppins(
                                color: AppColors.onGradient,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (result == true) {
      debugPrint(
        '[ManageTeachers] Dialog confirmed — starting teacher creation',
      );
      final teacherId = idController.text.trim();
      final teacherName = nameController.text.trim();
      final teacherPassword = passwordController.text;
      final className = selectedClass ?? '';
      final section = selectedSection ?? '';
      final subject = subjectController.text.trim();
      final email = '$teacherId@aimacademy.local';

      debugPrint(
        '[ManageTeachers] Teacher ID: "$teacherId", Name: "$teacherName", '
        'Class: "$className", Section: "$section", Subject: "$subject"',
      );

      try {
        // Step 1: Create Firebase Auth user.
        // NOTE: On client SDKs, createUserWithEmailAndPassword switches the
        // current auth session to the newly created teacher. This is fine
        // because the Firestore "teacher self-bootstrap" rule lets the new
        // teacher write their own users/{uid} profile.
        debugPrint('[ManageTeachers] Step 1: Creating Firebase Auth user...');
        final userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: email,
              password: teacherPassword,
            );
        final newTeacherUid = userCredential.user!.uid;
        debugPrint(
          '[ManageTeachers] ✅ Firebase Auth user created: $newTeacherUid',
        );

        // Step 2: Store the teacher's Firestore profile keyed by their AUTH UID
        // (NOT the teacher ID), so the login lookup users/{authUid} succeeds.
        // Teachers are created with status 'pending' — the admin must approve
        // them before they can access their dashboard.
        debugPrint(
          '[ManageTeachers] 📤 WRITE users/$newTeacherUid to Firestore (create teacher)...',
        );
        await FirebaseFirestore.instance
            .collection('users')
            .doc(newTeacherUid)
            .set({
              'uid': newTeacherUid,
              'name': teacherName,
              'email': email,
              'studentId': teacherId,
              'role': 'teacher',
              'status': 'pending',
              'className': className,
              'section': section,
              'subject': subject,
              'createdAt': FieldValue.serverTimestamp(),
            });
        debugPrint(
          '[ManageTeachers] ✅ WRITE users/$newTeacherUid completed (create teacher).',
        );

        // Step 3: Sign out so the session is clean. The admin can log back in
        // with the dev bypass (2525) during development, or via their normal
        // Firebase credentials in production.
        debugPrint('[ManageTeachers] Signing out after teacher creation...');
        await FirebaseAuth.instance.signOut();
        debugPrint('[ManageTeachers] ✅ Signed out cleanly');

        if (!mounted) return;
        debugPrint(
          '[ManageTeachers] ✅ Teacher creation complete — showing success snackbar',
        );
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$teacherName added. Approve the teacher to activate their account.',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF22C55E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      } on FirebaseAuthException catch (e) {
        debugPrint(
          '[ManageTeachers] ❌ FirebaseAuthException caught: ${e.code}',
        );
        if (!mounted) return;
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.code == 'email-already-in-use'
                  ? 'This Teacher ID is already registered'
                  : 'Failed to add teacher: ${e.message}',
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
      } catch (e) {
        debugPrint('[ManageTeachers] ❌ Generic exception caught: $e');
        if (!mounted) return;
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to add teacher. Error: $e',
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

    idController.dispose();
    nameController.dispose();
    passwordController.dispose();
    classController.dispose();
    sectionController.dispose();
    subjectController.dispose();
  }

  Future<void> _updateStatus(
    BuildContext context,
    String uid,
    String status,
    String name,
  ) async {
    // Optimistically update the local list.
    final index = _teachers.indexWhere((t) => t['id'] == uid);
    if (index != -1) {
      setState(() => _teachers[index]['status'] = status);
    }

    try {
      debugPrint(
        '[ManageTeachers] ✏️ UPDATE users/$uid { status: $status } (teacher=$name)',
      );
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'status': status,
      });
      debugPrint(
        '[ManageTeachers] ✅ UPDATE users/$uid completed (status=$status).',
      );

      if (!mounted) return;
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$name $status successfully',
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

  Future<void> _deleteTeacher(
    BuildContext context,
    String uid,
    String name,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.accentPink,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Remove Teacher?',
                style: GoogleFonts.poppins(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to remove $name?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx, false),
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground.withValues(
                            alpha: 0.1,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.poppins(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx, true),
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.accentPink.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.accentPink.withValues(alpha: 0.4),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Remove',
                          style: GoogleFonts.poppins(
                            color: AppColors.accentPink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm == true) {
      try {
        // Delete from Firestore
        debugPrint(
          '[ManageTeachers] 🗑️ DELETE users/$uid from Firestore (teacher=$name)...',
        );
        await FirebaseFirestore.instance.collection('users').doc(uid).delete();
        debugPrint(
          '[ManageTeachers] ✅ DELETE users/$uid completed (teacher=$name).',
        );

        // Try to delete Firebase Auth user (requires admin SDK, best effort)
        // Note: Full auth deletion requires Firebase Admin SDK on a server.
        // For now, we remove the Firestore record.

        if (!mounted) return;
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$name removed successfully',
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
      } catch (e) {
        if (!mounted) return;
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to remove teacher',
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
  }

  void _viewClass(
    BuildContext context,
    String teacherName,
    String className,
    String section,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherStudentsPage(
          teacherName: teacherName,
          className: className,
          section: section,
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return const Color(0xFF22C55E);
      case 'rejected':
        return AppColors.accentPink;
      default:
        return AppColors.primaryPurple;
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
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Manage Teachers',
                      style: GoogleFonts.poppins(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _addTeacher(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.buttonGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.add_rounded,
                              color: AppColors.onGradient,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Add',
                              style: GoogleFonts.poppins(
                                color: AppColors.onGradient,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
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
        child: CircularProgressIndicator(color: AppColors.textPrimary),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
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

    if (_teachers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.school_outlined,
              size: 64,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No teachers added yet',
              style: GoogleFonts.poppins(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Add" to register a teacher',
              style: GoogleFonts.poppins(
                color: AppColors.textSecondary.withValues(alpha: 0.6),
                fontSize: 13,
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
        itemCount: _teachers.length,
        itemBuilder: (context, index) {
          final data = _teachers[index];
          final uid = data['id'] as String? ?? '';
          final name = data['name'] as String? ?? 'Unknown';
          final studentId = data['studentId'] as String? ?? '';
          final className = data['className'] as String? ?? '';
          final section = data['section'] as String? ?? '';
          final subject = data['subject'] as String? ?? '';
          final status = data['status'] as String? ?? 'pending';
          final statusColor = _statusColor(status);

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
                              color: AppColors.onGradient,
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
                            if (className.isNotEmpty && section.isNotEmpty)
                              Text(
                                'Class $className-$section'
                                '${subject.isNotEmpty ? '  •  $subject' : ''}',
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
                          color: statusColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: GoogleFonts.poppins(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _deleteTeacher(context, uid, name),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.accentPink.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.accentPink,
                            size: 18,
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
                            onTap: () =>
                                _updateStatus(context, uid, 'approved', name),
                            child: Container(
                              height: 38,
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
                            onTap: () =>
                                _updateStatus(context, uid, 'rejected', name),
                            child: Container(
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.accentPink.withValues(
                                  alpha: 0.2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.accentPink.withValues(
                                    alpha: 0.4,
                                  ),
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
                  if (status == 'approved' &&
                      className.isNotEmpty &&
                      section.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () =>
                          _viewClass(context, name, className, section),
                      child: Container(
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground.withValues(
                            alpha: 0.08,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.borderColor.withValues(
                              alpha: 0.18,
                            ),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.people_outlined,
                              color: AppColors.textSecondary,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'View Class $className-$section',
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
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
