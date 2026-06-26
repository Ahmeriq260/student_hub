import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/course_controller.dart';
import '../models/course.dart';
import '../utils/app_theme.dart';
import '../validators/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/neon_button.dart';

/// Form to create a new course or edit an existing one.
///
/// Pass [existing] for edit mode; leave null for add mode. The form auto
/// pre-fills fields and switches its title/button label accordingly.
class CourseFormScreen extends StatefulWidget {
  final Course? existing;

  const CourseFormScreen({super.key, this.existing});

  bool get isEditing => existing != null;

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _descriptionCtrl =
        TextEditingController(text: widget.existing?.description ?? '');
    _titleCtrl.addListener(_revalidate);
    _descriptionCtrl.addListener(_revalidate);
    // Evaluate after first frame so prefilled values are reflected.
    WidgetsBinding.instance.addPostFrameCallback((_) => _revalidate());
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  void _revalidate() {
    final valid = Validators.courseTitle(_titleCtrl.text) == null &&
        Validators.courseDescription(_descriptionCtrl.text) == null;
    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final controller = context.read<CourseController>();
    bool ok;

    if (widget.isEditing) {
      ok = await controller.updateCourse(
        id: widget.existing!.id,
        title: _titleCtrl.text,
        description: _descriptionCtrl.text,
      );
    } else {
      final created = await controller.addCourse(
        title: _titleCtrl.text,
        description: _descriptionCtrl.text,
      );
      ok = created != null;
    }

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true); // signal success to caller
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              controller.errorMessage ?? 'Something went wrong. Try again.'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMutating = context.watch<CourseController>().isMutating;
    final isEditing = widget.isEditing;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Course' : 'Add Course'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: AppTheme.neonGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: AppTheme.glow(AppTheme.neonCyan,
                              intensity: 0.4),
                        ),
                        child: Icon(
                          isEditing
                              ? Icons.edit_outlined
                              : Icons.add_rounded,
                          color: const Color(0xFF001318),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEditing
                                  ? 'Update course details'
                                  : 'Create a new course',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isEditing
                                  ? 'Editing course #${widget.existing!.id}'
                                  : 'Sent as POST to /posts',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                AppTextField(
                  controller: _titleCtrl,
                  label: 'Course Title',
                  icon: Icons.title_rounded,
                  textCapitalization: TextCapitalization.sentences,
                  validator: Validators.courseTitle,
                ),
                const SizedBox(height: 14),

                AppTextField(
                  controller: _descriptionCtrl,
                  label: 'Description',
                  icon: Icons.description_outlined,
                  textCapitalization: TextCapitalization.sentences,
                  validator: Validators.courseDescription,
                  textInputAction: TextInputAction.newline,
                  keyboardType: TextInputType.multiline,
                  maxLines: 5,
                  minLines: 3,
                ),
                const SizedBox(height: 28),

                NeonButton(
                  label: isEditing ? 'Save Changes' : 'Create Course',
                  isLoading: isMutating,
                  onPressed: _isFormValid && !isMutating ? _submit : null,
                  icon: isEditing
                      ? Icons.check_rounded
                      : Icons.add_rounded,
                ),
                const SizedBox(height: 12),

                TextButton(
                  onPressed: isMutating
                      ? null
                      : () => Navigator.of(context).pop(false),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                  ),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
