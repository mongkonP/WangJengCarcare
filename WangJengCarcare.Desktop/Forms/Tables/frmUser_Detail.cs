using Microsoft.AspNetCore.Identity;
using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmUser_Detail : EntityDetailForm<User>
{
    public frmUser_Detail(
        IEntityService<User, long> service,
        IPasswordHasher<User> passwordHasher,
        User? entity = null)
        : base(service, entity, "User", passwordHasher)
    {
    }
}
