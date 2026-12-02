import { IoClose } from "react-icons/io5";
import { ROUTES } from "../../util/helper";
import { NavItems } from "./NavItems";
import { TicketDeskIcon } from "../Util/TicketDeskIcon";

interface SideNavBarProps {
  isOpen: boolean;
  onClose: () => void;
}

const SideNavBar = ({ isOpen, onClose }: SideNavBarProps) => {
  return (
    <>
      {/* Backdrop for the mobile / tablet drawer */}
      <div
        aria-hidden="true"
        onClick={onClose}
        className={`fixed inset-0 z-40 bg-black/35 transition-opacity lg:hidden ${
          isOpen ? "opacity-100" : "pointer-events-none opacity-0"
        }`}
      />

      <aside
        aria-label="Main navigation"
        className={`bg-ticketdesk-gray fixed inset-y-0 left-0 z-50 flex w-64 max-w-[80vw] flex-col overflow-y-auto border-r-[1.5px] border-gray-300 px-6 pt-6 pb-8 transition-transform duration-200 lg:sticky lg:top-0 lg:z-auto lg:h-dvh lg:w-60 lg:max-w-none lg:shrink-0 lg:translate-x-0 lg:pt-12 lg:pl-10 xl:w-64 ${
          isOpen ? "translate-x-0 shadow-2xl" : "-translate-x-full"
        }`}
      >
        <div className="flex items-center justify-between">
          <TicketDeskIcon />
          <button
            type="button"
            onClick={onClose}
            aria-label="Close navigation"
            className="cursor-pointer rounded-lg p-1.5 text-gray-600 hover:bg-gray-200 lg:hidden"
          >
            <IoClose size={22} />
          </button>
        </div>
        <div className="mt-7 flex flex-col">
          <NavItems ROUTES={ROUTES} setIsHamburgerMenuClicked={onClose} />
        </div>
      </aside>
    </>
  );
};

export default SideNavBar;
