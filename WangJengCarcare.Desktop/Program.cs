using Microsoft.Extensions.DependencyInjection;
using WangJengCarcare.Infrastructure.Extensions;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop
{
    internal static class Program
    {
        /// <summary>
        ///  The main entry point for the application.
        /// </summary>
        [STAThread]
        static void Main()
        {
            // To customize application configuration such as set high DPI settings or default font,
            // see https://aka.ms/applicationconfiguration.
            ApplicationConfiguration.Initialize();

            var services = new ServiceCollection();
            services.AddWangJengCarcareInfrastructure();
            using var serviceProvider = services.BuildServiceProvider();

            string? fullName = null;
            long? currentUserId = null;
            var isAdministrator = false;
            try
            {
                using var authenticationScope = serviceProvider.CreateScope();
                var authenticationService =
                    authenticationScope.ServiceProvider.GetRequiredService<AuthenticationService>();

                using var login = new frmLogin((username, password) =>
                {
                    var user = authenticationService.Authenticate(username, password);
                    if (user is null)
                    {
                        return false;
                    }

                    fullName = user.FullName;
                    currentUserId = user.Id;
                    isAdministrator = authenticationService.IsAdministrator(user.Id);
                    return true;
                });

                if (login.ShowDialog() != DialogResult.OK)
                {
                    return;
                }
            }
            catch (Exception exception)
            {
                MessageBox.Show(
                    $"ไม่สามารถเตรียมระบบเข้าสู่ระบบได้\n\n{exception.Message}",
                    "WangJeng Carcare",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error);
                return;
            }

            Application.Run(new frmMain(serviceProvider, currentUserId!.Value, fullName!, isAdministrator));
        }
    }
}