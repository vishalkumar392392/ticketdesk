import { RxHamburgerMenu } from "react-icons/rx";

type HamburgerMenuProps = {
  onClick: () => void;
};

export const HamburgerMenu = ({ onClick }: HamburgerMenuProps) => {
  return (
    <button
      type="button"
      onClick={onClick}
      aria-label="Open navigation"
      className="cursor-pointer rounded-lg p-2 hover:bg-gray-100 focus:ring-2 focus:ring-gray-200"
    >
      <RxHamburgerMenu size={22} />
    </button>
  );
};
