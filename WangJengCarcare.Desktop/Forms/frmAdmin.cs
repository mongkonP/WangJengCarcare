using WangJengCarcare.Desktop;

namespace WangJengCarcare.Desktop.Forms;

public sealed class frmAdmin : Form
{
    private readonly Action<Type> _openTableForm;

    public frmAdmin(Action<Type> openTableForm)
    {
        ArgumentNullException.ThrowIfNull(openTableForm);
        _openTableForm = openTableForm;

        Text = "Administrator - Database management";
        StartPosition = FormStartPosition.CenterParent;
        var workingArea = Screen.FromPoint(Cursor.Position).WorkingArea;
        var width = Math.Min(1050, Math.Max(640, workingArea.Width - 32));
        var height = Math.Min(700, Math.Max(480, workingArea.Height - 32));
        MinimumSize = new Size(Math.Min(850, width), Math.Min(580, height));
        Size = new Size(width, height);

        var tabs = new TabControl
        {
            Dock = DockStyle.Fill,
            Padding = new Point(12, 6)
        };
        tabs.TabPages.Add(CreateDatabaseSetupPage());

        foreach (var category in DatabaseTableCatalog.Categories)
        {
            tabs.TabPages.Add(CreateCategoryPage(category));
        }

        Controls.Add(tabs);
    }

    private static TabPage CreateDatabaseSetupPage()
    {
        var page = new TabPage("Step 1 - Database setup");
        var instructions = new Label
        {
            Dock = DockStyle.Fill,
            Padding = new Padding(20),
            TextAlign = ContentAlignment.TopLeft,
            Text =
                "เตรียมฐานข้อมูลก่อนเริ่มจัดการข้อมูลในระบบ\n\n" +
                "1. เปิด DATABASE\\01_CreateDatabaseTables.sql ด้วย SQL Server Management Studio แล้ว Execute\n" +
                "2. ข้อมูลตั้งต้นและ role ADMIN ถูกเพิ่มโดยสคริปต์ข้อ 1 แล้ว; สคริปต์ 02 เป็นข้อมูลทดลองเท่านั้น\n" +
                "3. ตั้งค่า ConnectionStrings:WangJengCarcareDB ในไฟล์ Infrastructure\\appsettings.json\n" +
                "4. เข้าสู่ระบบด้วยบัญชีที่มีบทบาท ADMIN และรหัสผ่านที่บันทึกไว้ในฐานข้อมูล\n\n" +
                "หลังติดตั้งแล้ว เลือกแท็บขั้นตอนถัดไปเพื่อเพิ่มหรือแก้ไขข้อมูลแต่ละกลุ่ม"
        };
        page.Controls.Add(instructions);
        return page;
    }

    private TabPage CreateCategoryPage(DatabaseTableCategory category)
    {
        var page = new TabPage(category.Name);
        var description = new Label
        {
            Height = 52,
            TextAlign = ContentAlignment.MiddleLeft,
            Dock = DockStyle.Top,
            Padding = new Padding(12),
            Text = category.Description
        };
        var buttons = new FlowLayoutPanel
        {
            AutoScroll = true,
            Dock = DockStyle.Fill,
            Padding = new Padding(12),
            WrapContents = true
        };

        foreach (var table in category.Tables)
        {
            var button = new Button
            {
                AutoEllipsis = true,
                Height = 44,
                Margin = new Padding(6),
                Text = table.Caption,
                Width = 190
            };
            button.Click += (_, _) => _openTableForm(table.FormType);
            buttons.Controls.Add(button);
        }

        page.Controls.Add(buttons);
        page.Controls.Add(description);
        return page;
    }
}
