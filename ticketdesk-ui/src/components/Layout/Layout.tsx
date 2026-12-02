import { useEffect, useState } from "react";
import { useLocation } from "react-router";
import SideNavBar from "../NavBar/SideNavBar";
import TopNavBar from "../NavBar/TopNavBar";

export const Layout = () => {
  const [isNavOpen, setIsNavOpen] = useState(false);
  const { pathname } = useLocation();

  // Close the mobile drawer whenever the route changes
  const [lastPathname, setLastPathname] = useState(pathname);
  if (pathname !== lastPathname) {
    setLastPathname(pathname);
    setIsNavOpen(false);
  }

  useEffect(() => {
    if (!isNavOpen) return;

    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === "Escape") setIsNavOpen(false);
    };
    const previousOverflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    document.addEventListener("keydown", closeOnEscape);

    return () => {
      document.body.style.overflow = previousOverflow;
      document.removeEventListener("keydown", closeOnEscape);
    };
  }, [isNavOpen]);

  return (
    <div className="flex min-h-dvh">
      <SideNavBar isOpen={isNavOpen} onClose={() => setIsNavOpen(false)} />
      <TopNavBar onMenuClick={() => setIsNavOpen(true)} />
    </div>
  );
};
