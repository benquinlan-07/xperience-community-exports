using NUnit.Framework.Legacy;
using XperienceCommunity.Exports.UITests.Helpers;

namespace XperienceCommunity.Exports.UITests.PageExtenders;

public class FormListPageExtenderTests : UITestBase
{
    [SetUp]
    public void Setup()
    {
        SetupDriver();
    }

    [Test]
    public void Export_Button_Triggers_Download()
    {
        NavigationHelpers.SignInToAdmin(WebDriver);
        FormHelper.GoToForms(WebDriver);

        var exportButton = WebDriver.FindByAttribute("aria-label", "Export");
        exportButton.Click();

        Thread.Sleep(2000);
        var files = Directory.GetFiles(DownloadsDirectory, "*.csv");
        ClassicAssert.IsTrue(files.Any(x => Path.GetFileName(x).StartsWith("Forms")), "No files were downloaded.");
    }

    [TearDown]
    public void TearDown()
    {
        TearDownDriver();
    }
}
