import 'package:flutter/material.dart' hide Banner;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/validators.dart';
import '../../../banner/domain/repositories/banner_repository.dart';
import '../../../banner/presentation/cubit/admin_banner_cubit.dart';

/// Banner qo'shish yoki tahrirlash formasi.
///
/// Maydonlar:
/// - title (uz, ru), subtitle (uz, ru)
/// - imageUrl
/// - gradientColors (2 ta hex)
/// - linkType (dropdown: product / category / url), linkId yoki linkUrl
/// - isActive (checkbox)
/// - sortOrder (raqam)
class AdminBannerFormPage extends StatefulWidget {
  const AdminBannerFormPage({super.key, this.bannerId});

  final String? bannerId;

  bool get isEdit => bannerId != null && bannerId != 'new';

  @override
  State<AdminBannerFormPage> createState() => _AdminBannerFormPageState();
}

class _AdminBannerFormPageState extends State<AdminBannerFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleUzCtrl = TextEditingController();
  final _titleRuCtrl = TextEditingController();
  final _subtitleUzCtrl = TextEditingController();
  final _subtitleRuCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  final _gradientFromCtrl = TextEditingController(text: '#C9956B');
  final _gradientToCtrl = TextEditingController(text: '#A87850');
  final _linkIdCtrl = TextEditingController();
  final _linkUrlCtrl = TextEditingController();
  final _sortOrderCtrl = TextEditingController(text: '0');

  String _linkType = 'product';
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      _loadExisting();
    }
  }

  void _loadExisting() {
    final state = context.read<AdminBannerCubit>().state;
    if (state is! AdminBannerLoaded) return;
    final b = state.banners.where((e) => e.id == widget.bannerId).firstOrNull;
    if (b == null) return;
    _titleUzCtrl.text = b.title.uz;
    _titleRuCtrl.text = b.title.ru;
    _subtitleUzCtrl.text = b.subtitle.uz;
    _subtitleRuCtrl.text = b.subtitle.ru;
    _imageUrlCtrl.text = b.imageUrl;
    if (b.gradientColors.length >= 2) {
      _gradientFromCtrl.text = b.gradientColors[0];
      _gradientToCtrl.text = b.gradientColors[1];
    }
    _linkType = b.linkType;
    _linkIdCtrl.text = b.linkId ?? '';
    _linkUrlCtrl.text = b.linkUrl ?? '';
    _sortOrderCtrl.text = b.sortOrder.toString();
    _isActive = b.isActive;
  }

  @override
  void dispose() {
    _titleUzCtrl.dispose();
    _titleRuCtrl.dispose();
    _subtitleUzCtrl.dispose();
    _subtitleRuCtrl.dispose();
    _imageUrlCtrl.dispose();
    _gradientFromCtrl.dispose();
    _gradientToCtrl.dispose();
    _linkIdCtrl.dispose();
    _linkUrlCtrl.dispose();
    _sortOrderCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final input = BannerInput(
      titleUz: _titleUzCtrl.text.trim(),
      titleRu: _titleRuCtrl.text.trim(),
      subtitleUz: _subtitleUzCtrl.text.trim(),
      subtitleRu: _subtitleRuCtrl.text.trim(),
      imageUrl: _imageUrlCtrl.text.trim(),
      gradientColors: [
        _gradientFromCtrl.text.trim(),
        _gradientToCtrl.text.trim(),
      ],
      linkType: _linkType,
      linkId: _linkType != 'url'
          ? (_linkIdCtrl.text.trim().isEmpty ? null : _linkIdCtrl.text.trim())
          : null,
      linkUrl: _linkType == 'url'
          ? (_linkUrlCtrl.text.trim().isEmpty ? null : _linkUrlCtrl.text.trim())
          : null,
      isActive: _isActive,
      sortOrder: int.tryParse(_sortOrderCtrl.text.trim()) ?? 0,
    );

    final cubit = context.read<AdminBannerCubit>();
    if (widget.isEdit) {
      cubit.update(widget.bannerId!, input);
    } else {
      cubit.create(input);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Bannerni tahrirlash' : 'Yangi banner'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.base),
          children: [
            _section('Sarlavha'),
            TextFormField(
              controller: _titleUzCtrl,
              decoration: AppDecorations.textField(hint: 'Title (uz)'),
              validator: (v) => AppValidators.required(v, 'Title uz'),
            ),
            const SizedBox(height: AppSizes.md),
            TextFormField(
              controller: _titleRuCtrl,
              decoration: AppDecorations.textField(hint: 'Title (ru)'),
              validator: (v) => AppValidators.required(v, 'Title ru'),
            ),
            const SizedBox(height: AppSizes.lg),

            _section('Tavsif'),
            TextFormField(
              controller: _subtitleUzCtrl,
              decoration: AppDecorations.textField(hint: 'Subtitle (uz)'),
            ),
            const SizedBox(height: AppSizes.md),
            TextFormField(
              controller: _subtitleRuCtrl,
              decoration: AppDecorations.textField(hint: 'Subtitle (ru)'),
            ),
            const SizedBox(height: AppSizes.lg),

            _section('Rasm va gradient'),
            TextFormField(
              controller: _imageUrlCtrl,
              decoration: AppDecorations.textField(hint: 'Image URL'),
            ),
            const SizedBox(height: AppSizes.md),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _gradientFromCtrl,
                    decoration: AppDecorations.textField(hint: '#C9956B'),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: TextFormField(
                    controller: _gradientToCtrl,
                    decoration: AppDecorations.textField(hint: '#A87850'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.lg),

            _section('Havola'),
            DropdownButtonFormField<String>(
              initialValue: _linkType,
              items: const [
                DropdownMenuItem(value: 'product', child: Text('Mahsulot')),
                DropdownMenuItem(value: 'category', child: Text('Kategoriya')),
                DropdownMenuItem(value: 'url', child: Text('Tashqi havola')),
              ],
              onChanged: (v) => setState(() => _linkType = v ?? 'product'),
              decoration: AppDecorations.textField(hint: 'Link type'),
            ),
            const SizedBox(height: AppSizes.md),
            if (_linkType == 'url')
              TextFormField(
                controller: _linkUrlCtrl,
                decoration: AppDecorations.textField(hint: 'https://...'),
              )
            else
              TextFormField(
                controller: _linkIdCtrl,
                decoration: AppDecorations.textField(
                  hint: _linkType == 'product' ? 'Product ID' : 'Category ID',
                ),
              ),
            const SizedBox(height: AppSizes.lg),

            _section('Holat'),
            SwitchListTile(
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
              title: const Text('Faol'),
              contentPadding: EdgeInsets.zero,
            ),
            TextFormField(
              controller: _sortOrderCtrl,
              decoration: AppDecorations.textField(hint: 'Tartib raqami'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSizes.xl),

            ElevatedButton(
              onPressed: _save,
              child: Text(widget.isEdit ? 'Saqlash' : "Qo'shish"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.sm),
      child: Text(title, style: Theme.of(context).textTheme.displaySmall),
    );
  }
}
