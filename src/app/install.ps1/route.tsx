import { NextResponse } from "next/server";

import fs from "fs";
import path from "path";

export const dynamic = "force-static"

const file_path = path.join(process.cwd(), "scripts", "install", "windows.ps1");
const script_content = fs.readFileSync(file_path, "utf8");

export async function GET() {
    return new NextResponse(script_content, {
        headers: {
            "Content-Type": "text/plain; charset=utf-8",
        },
    });
}
