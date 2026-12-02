import { Outlet } from "react-router";
import { LoggedInUser } from "../Util/LoggedInUser";
import { PageBreadcrumb } from "./PageBreadcrumb";
import { NotificationBell } from "../Notifications/NotificationBell";
import { HamburgerMenu } from "../Util/HamburgerMenu";

interface TopNavBarProps {
  onMenuClick: () => void;
}

const TopNavBar = ({ onMenuClick }: TopNavBarProps) => {
  return (
    <div className="min-w-0 flex-1 px-4 sm:px-6 lg:px-10">
      <div className="flex w-full items-center justify-between gap-3 py-4 sm:py-6 lg:py-10">
        <div className="flex min-w-0 items-center gap-2">
          <div className="lg:hidden">
            <HamburgerMenu onClick={onMenuClick} />
          </div>
          <PageBreadcrumb />
        </div>
        <div className="flex shrink-0 items-center gap-2 sm:gap-3">
          <NotificationBell />
          <LoggedInUser />
        </div>
      </div>
      <Outlet />
    </div>
  );
};

export default TopNavBar;
