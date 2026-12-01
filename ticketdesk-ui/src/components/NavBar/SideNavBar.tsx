import { ROUTES } from "../../util/helper";
import { NavItems } from "./NavItems";
import { TicketDeskIcon } from "../Util/TicketDeskIcon";

const SideNavBar = () => {
  return (
    <div className="bg-ticketdesk-gray w-[20%] border-r-[1.5px] border-gray-300 pt-12 pl-10">
      <TicketDeskIcon />
      <div className="mt-7 flex flex-col">
        <NavItems ROUTES={ROUTES} />
      </div>
    </div>
  );
};

export default SideNavBar;
