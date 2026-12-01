import { createApi } from "@reduxjs/toolkit/query/react";
import { baseQueryWithLoader } from "./baseQuery";

export const baseApi = createApi({
  reducerPath: "ticketDeskApi",

  baseQuery: baseQueryWithLoader,

  tagTypes: ["Users", "Tickets", "Assets", "Comments", "Notifications", "Auth"],

  endpoints: () => ({}),
});
