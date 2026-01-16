import 'package:flutter/material.dart';
import '../labels/label.dart';
import '../labels/label_registry.dart';

/// Dialog for creating/editing user labels
class LabelEditorDialog extends StatefulWidget {
  final Label? existingLabel;
  final Function(Label)? onSave;

  const LabelEditorDialog({super.key, this.existingLabel, this.onSave});

  @override
  State<LabelEditorDialog> createState() => _LabelEditorDialogState();
}

class _LabelEditorDialogState extends State<LabelEditorDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late Color _selectedColor;
  late IconData _selectedIcon;

  final List<Color> _colorOptions = [
    const Color(0xFF4FC3F7),
    const Color(0xFF29B6F6),
    const Color(0xFF26C6DA),
    const Color(0xFF66BB6A),
    const Color(0xFF8BC34A),
    const Color(0xFFAB47BC),
    const Color(0xFF7E57C2),
    const Color(0xFFEF5350),
    const Color(0xFFFF7043),
    const Color(0xFFFFA726),
    const Color(0xFFFFCA28),
    const Color(0xFFF06292),
  ];

  final List<IconData> _iconOptions = [
    Icons.label,
    Icons.bookmark,
    Icons.star,
    Icons.favorite,
    Icons.flag,
    Icons.push_pin,
    Icons.lightbulb,
    Icons.school,
    Icons.science,
    Icons.psychology,
    Icons.functions,
    Icons.insights,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingLabel?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.existingLabel?.description ?? '',
    );
    _selectedColor = widget.existingLabel?.color ?? _colorOptions[0];
    _selectedIcon = widget.existingLabel?.icon ?? _iconOptions[0];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.isEmpty) return;

    final label = Label(
      id:
          widget.existingLabel?.id ??
          'user_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text,
      category: LabelCategory.userCreated,
      color: _selectedColor,
      icon: _selectedIcon,
      isUserCreated: true,
      createdAt: DateTime.now(),
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
    );

    widget.onSave?.call(label);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(_selectedIcon, color: _selectedColor),
                const SizedBox(width: 12),
                Text(
                  widget.existingLabel == null ? 'New Label' : 'Edit Label',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Name input
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Label Name',
                labelStyle: const TextStyle(color: Colors.white54),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: _selectedColor),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description input
            TextField(
              controller: _descriptionController,
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Description (optional)',
                labelStyle: const TextStyle(color: Colors.white54),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: _selectedColor),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Color picker
            const Text(
              'Color',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colorOptions.map((color) {
                final isSelected = _selectedColor == color;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 2)
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Icon picker
            const Text(
              'Icon',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _iconOptions.map((icon) {
                final isSelected = _selectedIcon == icon;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIcon = icon),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _selectedColor.withValues(alpha: 0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? _selectedColor : Colors.white24,
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: isSelected ? _selectedColor : Colors.white54,
                      size: 20,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(widget.existingLabel == null ? 'Create' : 'Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Panel showing user's saved labels with management options
class SavedLabelsPanel extends StatefulWidget {
  final Function(Label)? onLabelTap;
  final Function(Label)? onLabelEdit;
  final Function(Label)? onLabelDelete;

  const SavedLabelsPanel({
    super.key,
    this.onLabelTap,
    this.onLabelEdit,
    this.onLabelDelete,
  });

  @override
  State<SavedLabelsPanel> createState() => _SavedLabelsPanelState();
}

class _SavedLabelsPanelState extends State<SavedLabelsPanel> {
  final _registry = LabelRegistry();

  void _createLabel() {
    showDialog(
      context: context,
      builder: (context) => LabelEditorDialog(
        onSave: (label) {
          _registry.register(label);
          setState(() {});
        },
      ),
    );
  }

  void _editLabel(Label label) {
    showDialog(
      context: context,
      builder: (context) => LabelEditorDialog(
        existingLabel: label,
        onSave: (updatedLabel) {
          _registry.register(updatedLabel);
          setState(() {});
          widget.onLabelEdit?.call(updatedLabel);
        },
      ),
    );
  }

  void _deleteLabel(Label label) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text(
          'Delete Label?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to delete "${label.name}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _registry.remove(label.id);
              setState(() {});
              Navigator.of(context).pop();
              widget.onLabelDelete?.call(label);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFEF5350)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userLabels = _registry.userLabels;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF12121E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white12)),
            ),
            child: Row(
              children: [
                const Icon(Icons.label, color: Colors.white54, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'My Labels',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add, size: 18),
                  color: const Color(0xFF4FC3F7),
                  onPressed: _createLabel,
                  tooltip: 'Create Label',
                ),
              ],
            ),
          ),

          // Label list
          if (userLabels.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No custom labels yet.\nTap + to create one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: userLabels.length,
                itemBuilder: (context, index) {
                  final label = userLabels[index];
                  return _LabelTile(
                    label: label,
                    onTap: () => widget.onLabelTap?.call(label),
                    onEdit: () => _editLabel(label),
                    onDelete: () => _deleteLabel(label),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _LabelTile extends StatelessWidget {
  final Label label;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _LabelTile({
    required this.label,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: label.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                label.icon ?? Icons.label,
                color: label.color,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label.name, style: const TextStyle(color: Colors.white)),
                  if (label.description != null)
                    Text(
                      label.description!,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert,
                color: Colors.white38,
                size: 18,
              ),
              color: const Color(0xFF1A1A2E),
              onSelected: (value) {
                if (value == 'edit') onEdit?.call();
                if (value == 'delete') onDelete?.call();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.white54, size: 16),
                      SizedBox(width: 8),
                      Text('Edit', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Color(0xFFEF5350), size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Delete',
                        style: TextStyle(color: Color(0xFFEF5350)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick button to add something to a user label
class AddToLabelButton extends StatelessWidget {
  final String? contentId;
  final Function(Label)? onLabelSelected;

  const AddToLabelButton({super.key, this.contentId, this.onLabelSelected});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.label_outline),
      color: Colors.white54,
      onPressed: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: const Color(0xFF1A1A2E),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (context) => _LabelPickerSheet(
            onLabelSelected: (label) {
              onLabelSelected?.call(label);
              Navigator.of(context).pop();
            },
          ),
        );
      },
      tooltip: 'Add to Label',
    );
  }
}

class _LabelPickerSheet extends StatelessWidget {
  final Function(Label)? onLabelSelected;

  const _LabelPickerSheet({this.onLabelSelected});

  @override
  Widget build(BuildContext context) {
    final registry = LabelRegistry();
    final userLabels = registry.userLabels;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add to Label',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          if (userLabels.isEmpty)
            const Text(
              'No custom labels. Create one first.',
              style: TextStyle(color: Colors.white54),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: userLabels.map((label) {
                return ActionChip(
                  avatar: Icon(
                    label.icon ?? Icons.label,
                    color: label.color,
                    size: 16,
                  ),
                  label: Text(label.name, style: TextStyle(color: label.color)),
                  backgroundColor: label.color.withValues(alpha: 0.1),
                  side: BorderSide(color: label.color.withValues(alpha: 0.3)),
                  onPressed: () => onLabelSelected?.call(label),
                );
              }).toList(),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
