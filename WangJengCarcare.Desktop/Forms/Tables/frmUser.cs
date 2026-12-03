using Microsoft.AspNetCore.Identity;
using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmUser : EntityGridForm<User>
{
    public frmUser(
        IEntityService<User, long> service,
        IPasswordHasher<User> passwordHasher)
        : base(service, entity => new frmUser_Detail(service, passwordHasher, entity), "User")
    {
    }
}