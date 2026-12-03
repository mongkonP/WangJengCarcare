using Microsoft.Extensions.DependencyInjection;
using TORServices.WinForms;
using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop;

public sealed class frmMain : frmMain_Base
{
    private readonly IServiceProvider _serviceProvider;
    private readonly long _currentUserId;
    private readonly bool _isAdministrator;

    public frmMain(
        IServiceProvider serviceProvider,
        long currentUserId,
        string fullName,
        bool isAdministrator)
    {
        ArgumentNullException.ThrowIfNull(serviceProvider);
        _serviceProvider = serviceProvider;
        _currentUserId = currentUserId;
        _isAdministrator = isAdministrator;
        Text = $"WangJeng Carcare - {fullName}";

        mnuSetting.Visible = false;
        mnuDatabase.Enabled = isAdministrator;
        foreach (var category in DatabaseTableCatalog.Categories)
        {
            var categoryMenu = new ToolStripMenuItem(category.Name);
            foreach (var table in category.Tables)
            {
                var tableMenu = new ToolStripMenuItem(table.Caption);
                tableMenu.Click += (_, _) => OpenDatabaseForm(table.FormType);
                categoryMenu.DropDownItems.Add(tableMenu);
            }

            mnuDatabase.DropDownItems.Add(categoryMenu);
        }

        var adminMenu = new ToolStripMenuItem("Administration")
        {
            Enabled = isAdministrator
        };
        adminMenu.Click += (_, _) => OpenAdminForm();
        menuStrip1.Items.Insert(menuStrip1.Items.IndexOf(mnuExit), adminMenu);
        menuStrip1.Items.Insert(
            menuStrip1.Items.IndexOf(mnuExit),
            new ToolStripLabel($"Signed in: {fullName}"));
    }

    private void OpenDatabaseForm(Type formType)
    {
        if (!_isAdministrator)
        {
            MessageBox.Show(
                "Administrator access is required.",
                "Access denied",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning);
            return;
        }

        foreach (Form child in MdiChildren)
        {
            if (child.GetType() == formType)
            {
                child.Activate();
                return;
            }
        }

        var scope = _serviceProvider.CreateScope();
        try
        {
            scope.ServiceProvider
                .GetRequiredService<CurrentUserContext>()
                .SetUser(_currentUserId);
            var form = (Form)ActivatorUtilities.CreateInstance(scope.ServiceProvider, formType);
            form.MdiParent = this;
            form.FormClosed += (_, _) => scope.Dispose();
            form.Show();
        }
        catch
        {
            scope.Dispose();
            throw;
        }
    }

    private void OpenAdminForm()
    {
        foreach (Form child in MdiChildren)
        {
            if (child is frmAdmin)
            {
                child.Activate();
                return;
            }
        }

        var form = new frmAdmin(OpenDatabaseForm)
        {
            MdiParent = this
        };
        form.Show();
    }
}
