using TORServices.WinForms;

namespace WangJengCarcare.Desktop;

public sealed class frmLogin : frmLogin_Base
{
    public frmLogin(Func<string, string, bool> authenticationHandler)
    {
        ArgumentNullException.ThrowIfNull(authenticationHandler);
        AuthenticationHandler = authenticationHandler;
        Text = "WangJeng Carcare - Login";
    }
}
