using OpenQA.Selenium;
using OpenQA.Selenium.Edge;

namespace XperienceCommunity.Exports.UITests;

public abstract class UITestBase
{
    protected WebDriver WebDriver { get; private set; } = null!;
    protected string DownloadsDirectory { get; private set; } = null!;

    protected void SetupDriver()
    {
        // Define the desired download path
        DownloadsDirectory = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Downloads"); // Change this to your preferred path

        if (Directory.Exists(DownloadsDirectory))
            Directory.Delete(DownloadsDirectory, true);

        Directory.CreateDirectory(DownloadsDirectory);

        // Create EdgeOptions object
        var edgeOptions = new EdgeOptions();

        // Add the preferences to EdgeOptions
        edgeOptions.AddUserProfilePreference("download.default_directory", DownloadsDirectory);

        WebDriver = new EdgeDriver(edgeOptions);

        WebDriver.Manage().Timeouts().ImplicitWait = TimeSpan.FromSeconds(Constants.DefaultImplicitWaitTimeSeconds);
    }

    protected void TearDownDriver()
    {
        WebDriver?.Quit();
        WebDriver?.Dispose();
    }
}
