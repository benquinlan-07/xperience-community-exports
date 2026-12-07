using NUnit.Framework.Legacy;
using XperienceCommunity.Exports.UITests.Helpers;

namespace XperienceCommunity.Exports.UITests.PageExtenders;

public class CommerceListPageExtenderTests : UITestBase
{
    [SetUp]
    public void Setup()
    {
        SetupDriver();
    }

    [TestCase("/admin/customers", "Customers")]
    [TestCase("/admin/orders", "Orders")]
    public void Export_Button_Triggers_Download(string path, string filePrefix)
    {
        NavigationHelpers.SignInToAdmin(WebDriver);
        NavigationHelpers.GoToPath(WebDriver, path);

        var exportButton = WebDriver.FindByAttribute("aria-label", "Export");
        exportButton.Click();

        Thread.Sleep(2000);
        var files = Directory.GetFiles(DownloadsDirectory, "*.csv");
        ClassicAssert.IsTrue(
            files.Any(x => Path.GetFileName(x).StartsWith(filePrefix)),
            "No files were downloaded.");
    }

    [TearDown]
    public void TearDown()
    {
        TearDownDriver();
    }
}
