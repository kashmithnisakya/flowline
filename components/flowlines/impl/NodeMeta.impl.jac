impl NodeMeta(step: StepView, showOwner: bool = True) -> JsxElement {
    return <span className="mt-0.5 flex min-w-0 flex-col text-xs leading-[18px] text-text-tertiary">
        {
            if showOwner {
                <span key="owner" className="truncate">{ownerWord(step.owner)}</span>
            }
        }
        <span className="num truncate">{nodeCount(step)}</span>
    </span>;
}
