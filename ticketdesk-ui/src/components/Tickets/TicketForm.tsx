import { TicketFormDetails } from "./TicketFormDetails";
import { TicketFormReview } from "./TicketFormReview";
import { TicketFormBasics } from "./TicketFormBasics";
import { useForm } from "react-hook-form";
import { useState } from "react";
import { TiTickOutline } from "react-icons/ti";
import { useCreateTicketMutation } from "../../services/tickets/ticketApi";
import { useDispatch } from "react-redux";
import { showModal } from "../../redux/errorSlice";

export interface AffectedAssetFormValue {
  assetId: number | null;
  searchText: string;
}

export interface FormData {
  title: string;
  category: string;
  priority: string;
  description: string;
  assets: AffectedAssetFormValue[];
  acceptTerms: boolean;
}
export const TicketForm = () => {
  const {
    control,
    handleSubmit,
    setValue,
    formState: { errors },
  } = useForm<FormData>({
    mode: "onChange",
    defaultValues: {
      title: "",
      category: "Network",
      priority: "High",
      description: "",
      assets: [{ assetId: null, searchText: "" }],
      acceptTerms: false,
    },
  });

  const [step, setStep] = useState(1);
  const [createTicket] = useCreateTicketMutation();

  const dispatch = useDispatch();

  const onSubmit = async (data: FormData) => {
    const payload = {
      title: data.title.trim(),
      category: data.category.toUpperCase(),
      priority: data.priority.toUpperCase(),
      description: data.description.trim(),
      affectedAssetIds: data.assets.flatMap(({ assetId }) =>
        assetId === null ? [] : [assetId],
      ),
    };

    const response = await createTicket(payload).unwrap();
    if (response?.statusCode === 201) {
      dispatch(
        showModal({
          open: true,
          title: "Ticket Created successfully",
          statusCode: 201,
          redirectUrl: "/tickets",
          message:
            "Your issue will be resolved shortly. Please except to receive an update in 24 hours.",
        }),
      );
    }
  };
  return (
    <form className="w-full pb-8" onSubmit={handleSubmit(onSubmit)}>
      <div className="mb-6 flex items-center gap-2 text-sm sm:gap-6 sm:text-base">
        <div className="flex items-center gap-1">
          <div
            className={`flex h-6 w-6 shrink-0 items-center justify-center rounded-full border ${step === 1 ? "border-ticketdesk-green border-2" : "border-gray-400"} ${step >= 2 ? "bg-ticketdesk-green" : "bg-white"}`}
          >
            {step >= 2 ? <TiTickOutline color="white" /> : 1}
          </div>
          <div
            className={`${step == 1 ? "text-ticketdesk-green" : "text-gray-600"}`}
          >
            Basics
          </div>
        </div>
        <hr className="w-4 shrink-0 border-gray-400 sm:w-6" />
        <div className="flex items-center gap-1">
          <div
            className={`flex h-6 w-6 shrink-0 items-center justify-center rounded-full border border-gray-400 ${step === 2 ? "border-ticketdesk-green border-2" : "border-gray-400"} ${step >= 3 ? "bg-ticketdesk-green" : "bg-white"}`}
          >
            {step >= 3 ? <TiTickOutline color="white" /> : 2}
          </div>
          <div
            className={`${step == 2 ? "text-ticketdesk-green" : "text-gray-600"}`}
          >
            Details
          </div>
        </div>
        <hr className="w-4 shrink-0 border-gray-400 sm:w-6" />

        <div className="flex items-center gap-1">
          <div
            className={`flex h-6 w-6 shrink-0 items-center justify-center rounded-full border border-gray-400 ${step === 3 ? "border-ticketdesk-green border-2" : "border-gray-400"} ${step >= 4 ? "bg-ticketdesk-green" : "bg-white"}`}
          >
            {step >= 4 ? <TiTickOutline color="white" /> : 3}
          </div>
          <div
            className={`${step == 3 ? "text-ticketdesk-green" : "text-gray-600"}`}
          >
            Review
          </div>
        </div>
      </div>
      <div className="grid w-full grid-cols-1 items-start gap-6 xl:grid-cols-3">
        <div
          className={`min-w-0 ${step != 1 ? "pointer-events-none hidden text-gray-400 opacity-60 select-none xl:block" : "bg-white"}`}
        >
          <TicketFormBasics
            control={control}
            errors={errors}
            setStep={setStep}
          />
        </div>
        <div
          className={`min-w-0 ${step != 2 ? "pointer-events-none hidden text-gray-400 opacity-60 select-none xl:block" : "bg-white"}`}
        >
          <TicketFormDetails
            control={control}
            errors={errors}
            setStep={setStep}
            setValue={setValue}
          />
        </div>
        <div
          className={`min-w-0 ${step != 3 ? "pointer-events-none hidden text-gray-400 opacity-60 select-none xl:block" : "bg-white"}`}
        >
          <TicketFormReview control={control} />
        </div>
      </div>
    </form>
  );
};
