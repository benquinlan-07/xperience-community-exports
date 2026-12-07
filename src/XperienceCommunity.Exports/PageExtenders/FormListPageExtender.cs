using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using CMS.DataEngine;
using CMS.DataEngine.Query;
using CMS.OnlineForms;
using Kentico.Xperience.Admin.Base;
using Kentico.Xperience.Admin.DigitalMarketing.UIPages;
using XperienceCommunity.Exports.PageExtenders;
using XperienceCommunity.Exports.PageExtenders.Base;
using XperienceCommunity.Exports.Transformers;

[assembly: PageExtender(typeof(FormListPageExtender))]

namespace XperienceCommunity.Exports.PageExtenders;

public class FormListPageExtender : ExportPageExtender<FormList>
{
    private readonly IInfoProvider<BizFormInfo> _bizFormInfoProvider;
    private readonly IWorkspacePermissionEvaluator _workspacePermissionEvaluator;

    public FormListPageExtender(IUIPermissionEvaluator permissionEvaluator,
        IInfoProvider<BizFormInfo> bizFormInfoProvider,
        IWorkspacePermissionEvaluator workspacePermissionEvaluator,
        IEnumerable<IExportDataTransformer> exportTransformations)
        : base(permissionEvaluator, exportTransformations)
    {
        _bizFormInfoProvider = bizFormInfoProvider;
        _workspacePermissionEvaluator = workspacePermissionEvaluator;
    }

    protected override async Task<bool> CanSeeExportAction()
    {
        var count = await _bizFormInfoProvider.Get()
            .WhereEquals(nameof(BizFormInfo.FormWorkspaceID), Page.WorkspaceIdentifier.WorkspaceID)
            .GetCountAsync();
        return count > 0;
    }

    protected override Task<string> GetFileNamePrefix() => Task.FromResult("Forms");

    protected override async Task<bool> HasExportPermission()
    {
        var result = await _workspacePermissionEvaluator.Evaluate(
            FormsApplication.EXPORT_PERMISSION,
            typeof(FormsApplication),
            Page.WorkspaceIdentifier.WorkspaceID);

        return result.Succeeded;
    }

    protected override bool CanExportColumn(string columnName)
    {
        return !BizFormInfo.TYPEINFO.SensitiveColumns?.Contains(columnName) ?? base.CanExportColumn(columnName);
    }

    [PageCommand(CommandName = EXPORT_COMMAND, Permission = FormsApplication.EXPORT_PERMISSION)]
    public override async Task<ICommandResponse> ExportCommandHandler(CancellationToken cancellationToken = default)
    {
        await EnsureExportPermission();

        var dcs = await _bizFormInfoProvider.Get()
            .WhereEquals(nameof(BizFormInfo.FormWorkspaceID), Page.WorkspaceIdentifier.WorkspaceID)
            .OrderBy(nameof(BizFormInfo.FormID))
            .GetDataContainerResultAsync(cancellationToken: cancellationToken);

        return await Export(dcs, cancellationToken);
    }
}
