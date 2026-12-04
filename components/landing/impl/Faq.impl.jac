impl Faq -> JsxElement {
    return <SpineStep anchor="faq">
        <div className="lp-step-grid items-start">
            <StepCopy label="Answers">{'Straight answers, including the "not yet" ones.'}</StepCopy>
            <div>
                {
                    for (i, f) in enumerate(FAQS) {
                        <details key={f.q} open={i == 0} className="group border-b py-4">
                            <summary
                                className="flex cursor-pointer list-none items-start justify-between gap-6 text-base font-medium [&::-webkit-details-marker]:hidden"
                            >
                                {f.q}
                                <svg
                                    width={16}
                                    height={16}
                                    viewBox="0 0 16 16"
                                    aria-hidden="true"
                                    className="mt-1 shrink-0 text-text-tertiary transition-transform duration-150 group-open:rotate-180"
                                >
                                    <path
                                        d="m4.5 6.5 3.5 3.5 3.5-3.5"
                                        fill="none"
                                        stroke="currentColor"
                                        strokeWidth={1.6}
                                        strokeLinecap="round"
                                        strokeLinejoin="round"
                                    />
                                </svg>
                            </summary>
                            <p
                                className="mt-2 max-w-[62ch] text-[15px] leading-[1.55] text-text-secondary"
                            >{f.a}</p>
                        </details>
                    }
                }
            </div>
        </div>
    </SpineStep>;
}
