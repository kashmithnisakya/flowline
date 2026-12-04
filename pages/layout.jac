import from "@jac/runtime" { Outlet, useLocation }
import from "react" { useEffect, useLayoutEffect }

glob PUBLIC_PATHS: list[str] = ["/", "/login"];

def:pub layout -> JsxLayout;
