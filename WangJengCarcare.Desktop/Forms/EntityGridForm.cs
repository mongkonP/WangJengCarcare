using System.Reflection;
using WangJengCarcare.Infrastructure.Services;
using TORServices.WinForms;

namespace WangJengCarcare.Desktop.Forms;

public abstract class EntityGridForm<TEntity> : frmDatagrid_base
    where TEntity : class, new()
{
    private readonly IEntityService<TEntity, long> _service;
    private readonly Func<TEntity?, EntityDetailForm<TEntity>> _createDetailForm;
    private List<TEntity> _rows = [];

    protected EntityGridForm(
        IEntityService<TEntity, long> service,
        Func<TEntity?, EntityDetailForm<TEntity>> createDetailForm,
        string title)
    {
        _service = service;
        _createDetailForm = createDetailForm;
        Text = title;
        MinimumSize = new Size(760, 500);
        StartPosition = FormStartPosition.CenterScreen;
    }

    protected virtual bool CanAdd => true;

    protected override void ConfigureGrid()
    {
        dgv.AutoGenerateColumns = false;
        dgv.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.None;
        dgv.ColumnHeadersHeight = 40;
        dgv.RowTemplate.Height = 32;
        dgv.Columns.Clear();

        var properties = GetGridProperties().ToArray();
        foreach (var property in properties)
        {
            dgv.Columns.Add(new DataGridViewTextBoxColumn
            {
                DataPropertyName = property.Name,
                HeaderText = FormatPropertyName(property.Name),
                Name = property.Name,
                SortMode = DataGridViewColumnSortMode.Automatic,
                AutoSizeMode = DataGridViewAutoSizeColumnMode.None,
                MinimumWidth = 90,
                Width = 160
            });
        }

        if (dgv.Columns.Count > 0)
        {
            dgv.Columns[dgv.Columns.Count - 1].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
        }

        btnAdd.Enabled = CanAdd;
        btnDelete.Enabled = typeof(TEntity).GetProperty("IsActive")?.PropertyType == typeof(bool);
    }

    protected override void LoadData()
    {
        try
        {
            _rows = _service.GetAll()
                .Where(IsActive)
                .ToList();
            ShowRows(_rows);
            lblStatus.Text = $"{_rows.Count} records";
        }
        catch (Exception exception)
        {
            lblStatus.Text = "Load failed";
            MessageBox.Show(exception.Message, "Load error", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    protected override void SearchData()
    {
        var term = txtSearch.Text.Trim();
        var filtered = string.IsNullOrEmpty(term)
            ? _rows
            : _rows.Where(entity => GetGridProperties().Any(property =>
                Convert.ToString(property.GetValue(entity))?.Contains(
                    term,
                    StringComparison.CurrentCultureIgnoreCase) == true)).ToList();

        ShowRows(filtered);
        lblStatus.Text = $"{filtered.Count} records";
    }

    protected override void AddData()
    {
        if (CanAdd)
        {
            OpenDetail(null);
        }
    }

    protected override void EditData()
    {
        if (dgv.CurrentRow?.DataBoundItem is TEntity entity)
        {
            OpenDetail(entity);
        }
    }

    protected override void DeleteData()
    {
        if (!btnDelete.Enabled || dgv.CurrentRow?.DataBoundItem is not TEntity entity)
        {
            return;
        }

        var result = MessageBox.Show(
            $"Deactivate this {typeof(TEntity).Name} record?",
            "Confirm",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);
        if (result != DialogResult.Yes)
        {
            return;
        }

        try
        {
            var id = typeof(TEntity).GetProperty("Id")?.GetValue(entity);
            if (id is not long key)
            {
                throw new InvalidOperationException($"{typeof(TEntity).Name} has no Int64 Id property.");
            }

            _service.Delete(key);
            RefreshData();
        }
        catch (Exception exception)
        {
            MessageBox.Show(exception.Message, "Delete error", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    private void OpenDetail(TEntity? entity)
    {
        using var form = _createDetailForm(entity);
        if (form.ShowDialog(this) == DialogResult.OK)
        {
            RefreshData();
        }
    }

    private void ShowRows(IEnumerable<TEntity> rows) => SetPagedData(rows);

    private static bool IsActive(TEntity entity)
    {
        var property = typeof(TEntity).GetProperty("IsActive");
        return property?.PropertyType != typeof(bool) || (bool)property.GetValue(entity)!;
    }

    private static IEnumerable<PropertyInfo> GetGridProperties() =>
        typeof(TEntity).GetProperties(BindingFlags.Instance | BindingFlags.Public)
            .Where(property => property.CanRead &&
                               IsDisplayableType(property.PropertyType) &&
                               property.Name is not "PasswordHash" and not "RowVersion");

    private static string FormatPropertyName(string propertyName) =>
        System.Text.RegularExpressions.Regex.Replace(propertyName, "([a-z0-9])([A-Z])", "$1 $2")
            .Replace(" Id", " ID", StringComparison.Ordinal);

    private static bool IsDisplayableType(Type propertyType)
    {
        var type = Nullable.GetUnderlyingType(propertyType) ?? propertyType;
        return type.IsPrimitive ||
               type.IsEnum ||
               type == typeof(string) ||
               type == typeof(decimal) ||
               type == typeof(DateTime) ||
               type == typeof(Guid);
    }
}
