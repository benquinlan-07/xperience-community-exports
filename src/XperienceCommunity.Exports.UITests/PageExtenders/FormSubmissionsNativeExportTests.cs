using NUnit.Framework.Legacy;
using XperienceCommunity.Exports.UITests.Helpers;

namespace XperienceCommunity.Exports.UITests.PageExtenders;

public class FormSubmissionsNativeExportTests : UITestBase
{
    [SetUp]
    public void Setup()
    {
        SetupDriver();
    }

    [Test]
    public void Native_Export_Button_Triggers_Download_With_Submissions()
    {
        NavigationHelpers.SignInToAdmin(WebDriver);
        FormHelper.EnsureContactFormSubmissions(WebDriver);
        FormHelper.GoToContactFormSubmissions(WebDriver);

        var exportButton = WebDriver.WithReducedWaitTime(driver => driver.FindByAttribute("aria-label", "Export"));
        exportButton.Click();
        var confirmExportButton = WebDriver.FindByAttribute("data-testid", "confirm-action");
        confirmExportButton.Click();

        var downloaded = SpinWait.SpinUntil(
            () => Directory.GetFiles(DownloadsDirectory, "*.csv").Length > 0,
            TimeSpan.FromSeconds(15));

        ClassicAssert.IsTrue(downloaded, "No files were downloaded.");
    }

    [TearDown]
    public void TearDown()
    {
        TearDownDriver();
    }
}
