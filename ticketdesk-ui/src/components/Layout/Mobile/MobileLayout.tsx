import { useState } from "react";
import { NavItems } from "../../NavBar/NavItems";
import { HamburgerMenu } from "../../Util/HamburgerMenu";
import { TicketDeskIcon } from "../../Util/TicketDeskIcon";
import { Outlet } from "react-router";

export const MobileLayout = () => {
  const [isHamburgerMenuClicked, setIsHamburgerMenuClicked] = useState(false);
  return (
    <div className="p-10">
      <div className="flex justify-between">
        <TicketDeskIcon />
        <HamburgerMenu
          setIsHamburgerMenuClicked={setIsHamburgerMenuClicked}
          isHamburgerMenuClicked={isHamburgerMenuClicked}
        />
      </div>
      <div className="mt-4 flex flex-col items-center">
        <NavItems
          setIsHamburgerMenuClicked={setIsHamburgerMenuClicked}
          isHamburgerMenuClicked={isHamburgerMenuClicked}
        />
        {!isHamburgerMenuClicked && <Outlet />}
      </div>
    </div>
  );
};
