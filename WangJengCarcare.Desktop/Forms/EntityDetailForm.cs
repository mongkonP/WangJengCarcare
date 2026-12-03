using System.Globalization;
using System.Reflection;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Identity;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;
using TORServices.WinForms;

namespace WangJengCarcare.Desktop.Forms;

public abstract class EntityDetailForm<TEntity> : frmDatagrid_Detail
    where TEntity : class, new()
{
    private readonly IEntityService<TEntity, long> _service;
    private readonly TEntity _entity;
    private readonly bool _isNew;
    private readonly IPasswordHasher<User>? _passwordHasher;
    private readonly Dictionary<PropertyInfo, Control> _editors = [];
    private TextBox? _passwordEditor;

    protected EntityDetailForm(
        IEntityService<TEntity, long> service,
        TEntity? entity,
        string title,
        IPasswordHasher<User>? passwordHasher = null)
    {
        _service = service;
        _isNew = entity is null;
        _entity = entity ?? new TEntity();
        _passwordHasher = passwordHasher;
        var properties = GetEditableProperties().ToArray();
        Text = title;
        frmName.Text = _isNew ? $"New {title}" : $"Edit {title}";
        Font = new Font("Segoe UI", 9.5F, FontStyle.Regular);
        StartPosition = FormStartPosition.CenterParent;

        var workingArea = Screen.FromPoint(Cursor.Position).WorkingArea;
        var width = Math.Min(1000, Math.Max(360, workingArea.Width - 48));
        var height = Math.Min(
            Math.Max(560, 190 + properties.Length * 42),
            Math.Max(360, workingArea.Height - 48));
        MinimumSize = new Size(Math.Min(760, width), Math.Min(520, height));
        Size = new Size(width, height);

        BuildEditor(properties);
    }

    protected override void SaveData()
    {
        try
        {
            foreach (var (property, control) in _editors)
            {
                property.SetValue(_entity, ReadValue(property, control));
            }

            if (_entity is User user)
            {
                var password = _passwordEditor?.Text ?? string.Empty;
                if (_isNew && string.IsNullOrWhiteSpace(password))
                {
                    throw new InvalidOperationException("A password is required for a new user.");
                }

                if (!string.IsNullOrWhiteSpace(password))
                {
                    if (password.Length < 12)
                    {
                        throw new InvalidOperationException("The password must contain at least 12 characters.");
                    }

                    if (_passwordHasher is null)
                    {
                        throw new InvalidOperationException("The password hasher is not configured.");
                    }

                    user.PasswordHash = _passwordHasher.HashPassword(user, password);
                }
            }

            if (_isNew)
            {
                _service.Insert(_entity);
            }
            else
            {
                _service.Update(_entity);
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception exception)
        {
            MessageBox.Show(exception.Message, "Save error", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    private void BuildEditor(IReadOnlyList<PropertyInfo> properties)
    {
        var panel = new Panel
        {
            AutoScroll = true,
            Dock = DockStyle.Fill,
            Padding = new Padding(20, 16, 20, 16)
        };
        var layout = new TableLayoutPanel
        {
            AutoSize = true,
            AutoSizeMode = AutoSizeMode.GrowAndShrink,
            ColumnCount = 2,
            Dock = DockStyle.Top,
            GrowStyle = TableLayoutPanelGrowStyle.AddRows,
            Padding = new Padding(4, 4, 4, 12)
        };
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 200));
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        panel.Controls.Add(layout);
        Controls.Add(panel);
        AddMetadataRows(layout);

        foreach (var property in properties)
        {
            var editor = CreateEditor(property);
            if (editor is null)
            {
                continue;
            }

            if (DocumentNumberDefinitions.TryGet(typeof(TEntity), out var definition) &&
                property.Name == definition.PropertyName &&
                editor is TextBox generatedCodeEditor)
            {
                generatedCodeEditor.ReadOnly = true;
                if (_isNew)
                {
                    generatedCodeEditor.PlaceholderText = "Generated when saved";
                }
            }

            var row = layout.RowCount++;
            layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
            layout.Controls.Add(new Label
            {
                AutoSize = false,
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleRight,
                Text = FormatPropertyName(property.Name),
                Margin = new Padding(3, 5, 12, 5)
            }, 0, row);
            editor.Dock = DockStyle.Fill;
            editor.Margin = new Padding(3, 5, 3, 5);
            layout.Controls.Add(editor, 1, row);
            _editors.Add(property, editor);
        }

        AddPasswordEditor(layout);
    }

    private void AddPasswordEditor(TableLayoutPanel layout)
    {
        if (typeof(TEntity) != typeof(User))
        {
            return;
        }

        var editor = new TextBox
        {
            Dock = DockStyle.Fill,
            UseSystemPasswordChar = true,
            PlaceholderText = _isNew
                ? "At least 12 characters"
                : "Leave blank to keep the current password",
            Margin = new Padding(3, 5, 3, 5)
        };
        var row = layout.RowCount++;
        layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        layout.Controls.Add(new Label
        {
            AutoSize = false,
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleRight,
            Text = _isNew ? "Password" : "Change password",
            Margin = new Padding(3, 5, 12, 5)
        }, 0, row);
        layout.Controls.Add(editor, 1, row);
        _passwordEditor = editor;
    }

    private void AddMetadataRows(TableLayoutPanel layout)
    {
        var id = typeof(TEntity).GetProperty("Id")?.GetValue(_entity);
        var idValue = id is long currentId ? currentId : 0;
        var auditInfo = idValue > 0 ? _service.GetAuditInfo(idValue) : null;
        var updatedAt = auditInfo?.UpdatedAt ??
                        typeof(TEntity).GetProperty("UpdatedAt")?.GetValue(_entity) as DateTime?;
        var updatedAtText = updatedAt?.ToLocalTime().ToString(
            "yyyy-MM-dd HH:mm:ss",
            CultureInfo.CurrentCulture) ?? string.Empty;
        var createdAt = _isNew
            ? null
            : typeof(TEntity).GetProperty("CreatedAt")?.GetValue(_entity) as DateTime?;

        AddReadOnlyRow(
            layout,
            "ID",
            idValue > 0
                ? idValue.ToString(CultureInfo.InvariantCulture)
                : "Assigned when saved");
        AddReadOnlyRow(
            layout,
            "Created at",
            FormatDateTime(createdAt));
        AddReadOnlyRow(layout, "Last modified", updatedAtText);
        AddReadOnlyRow(layout, "Modified by", auditInfo?.UpdatedBy ?? string.Empty);

        var lastLoginAt = typeof(TEntity).GetProperty("LastLoginAt");
        if (lastLoginAt is not null)
        {
            var value = _isNew ? null : lastLoginAt.GetValue(_entity) as DateTime?;
            AddReadOnlyRow(layout, "Last login", FormatDateTime(value));
        }
    }

    private static string FormatDateTime(DateTime? value) =>
        value is { } date && date > DateTime.MinValue
            ? date.ToLocalTime().ToString("yyyy-MM-dd HH:mm:ss", CultureInfo.CurrentCulture)
            : string.Empty;

    private static void AddReadOnlyRow(TableLayoutPanel layout, string labelText, string value)
    {
        var row = layout.RowCount++;
        layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        layout.Controls.Add(new Label
        {
            AutoSize = false,
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleRight,
            Text = labelText,
            Margin = new Padding(3, 5, 12, 5)
        }, 0, row);
        layout.Controls.Add(new TextBox
        {
            Dock = DockStyle.Fill,
            ReadOnly = true,
            BackColor = SystemColors.Control,
            Text = value,
            Margin = new Padding(3, 5, 3, 5),
            TabStop = false
        }, 1, row);
    }

    private static string FormatPropertyName(string propertyName) =>
        Regex.Replace(propertyName, "([a-z0-9])([A-Z])", "$1 $2")
            .Replace(" Id", " ID", StringComparison.Ordinal);

    private IEnumerable<PropertyInfo> GetEditableProperties() =>
        typeof(TEntity).GetProperties(BindingFlags.Instance | BindingFlags.Public)
            .Where(property => property.CanRead &&
                               property.CanWrite &&
                               property.Name is not "Id" and
                                   not "CreatedAt" and
                                   not "UpdatedAt" and
                                   not "LastLoginAt" and
                                   not "PasswordHash" and
                                   not "RowVersion" &&
                               IsSupportedType(property.PropertyType));

    private Control? CreateEditor(PropertyInfo property)
    {
        var propertyType = Nullable.GetUnderlyingType(property.PropertyType) ?? property.PropertyType;
        var value = property.GetValue(_entity);

        if (propertyType == typeof(bool))
        {
            return new CheckBox
            {
                Checked = value is true,
                AutoSize = true
            };
        }

        if (propertyType == typeof(DateTime))
        {
            var picker = new DateTimePicker
            {
                Format = DateTimePickerFormat.Custom,
                CustomFormat = "yyyy-MM-dd HH:mm:ss",
                ShowCheckBox = Nullable.GetUnderlyingType(property.PropertyType) is not null,
                Value = value is DateTime date ? ClampDate(date) : DateTime.Now
            };
            if (picker.ShowCheckBox)
            {
                picker.Checked = value is DateTime;
            }

            return picker;
        }

        if (propertyType.IsEnum)
        {
            var combo = new ComboBox
            {
                DropDownStyle = ComboBoxStyle.DropDownList
            };
            combo.Items.AddRange(Enum.GetValues(propertyType).Cast<object>().ToArray());
            if (value is not null)
            {
                combo.SelectedItem = value;
            }

            return combo;
        }

        return new TextBox
        {
            Text = Convert.ToString(value, CultureInfo.CurrentCulture) ?? string.Empty,
            Multiline = propertyType == typeof(string) && property.Name is "Notes" or "Description",
            Height = propertyType == typeof(string) && property.Name is "Notes" or "Description" ? 64 : 28
        };
    }

    private static object? ReadValue(PropertyInfo property, Control control)
    {
        var targetType = Nullable.GetUnderlyingType(property.PropertyType);
        var valueType = targetType ?? property.PropertyType;

        if (control is CheckBox checkBox)
        {
            return checkBox.Checked;
        }

        if (control is DateTimePicker picker)
        {
            return picker.ShowCheckBox && !picker.Checked
                ? null
                : picker.Value;
        }

        if (control is ComboBox combo)
        {
            return combo.SelectedItem;
        }

        var text = ((TextBox)control).Text.Trim();
        if (string.IsNullOrEmpty(text))
        {
            if (targetType is not null)
            {
                return null;
            }

            if (valueType == typeof(string))
            {
                return string.Empty;
            }

            throw new InvalidOperationException($"{property.Name} is required.");
        }

        if (valueType == typeof(string))
        {
            return text;
        }

        if (valueType == typeof(Guid))
        {
            return Guid.Parse(text);
        }

        if (valueType == typeof(long))
        {
            return long.Parse(text, NumberStyles.Integer, CultureInfo.CurrentCulture);
        }

        if (valueType == typeof(int))
        {
            return int.Parse(text, NumberStyles.Integer, CultureInfo.CurrentCulture);
        }

        if (valueType == typeof(decimal))
        {
            return decimal.Parse(text, NumberStyles.Number, CultureInfo.CurrentCulture);
        }

        if (valueType == typeof(double))
        {
            return double.Parse(text, NumberStyles.Float | NumberStyles.AllowThousands, CultureInfo.CurrentCulture);
        }

        if (valueType == typeof(short))
        {
            return short.Parse(text, NumberStyles.Integer, CultureInfo.CurrentCulture);
        }

        if (valueType == typeof(byte))
        {
            return byte.Parse(text, NumberStyles.Integer, CultureInfo.CurrentCulture);
        }

        return Convert.ChangeType(text, valueType, CultureInfo.CurrentCulture);
    }

    private static bool IsSupportedType(Type propertyType)
    {
        var type = Nullable.GetUnderlyingType(propertyType) ?? propertyType;
        return type.IsPrimitive ||
               type.IsEnum ||
               type == typeof(string) ||
               type == typeof(decimal) ||
               type == typeof(DateTime) ||
               type == typeof(Guid);
    }

    private static DateTime ClampDate(DateTime date) =>
        date < DateTimePicker.MinimumDateTime
            ? DateTimePicker.MinimumDateTime
            : date > DateTimePicker.MaximumDateTime
                ? DateTimePicker.MaximumDateTime
                : date;
}
