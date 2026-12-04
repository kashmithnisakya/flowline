import from "@jac/runtime" { Navigate, Outlet, navigate, useLocation }
import from "react" { useEffect, useLayoutEffect }

glob PUBLIC_PATHS: list[str] = ["/", "/login"];

def:pub layout -> JsxLayout;
