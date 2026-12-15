// A buyer applies to become a seller (P2-08, scope 2.1). The ID photos are
// uploaded first to the private seller-documents bucket under the user's own
// folder; the owner reviews the application by hand (section 18.2).
import { adminClient, callerId, corsHeaders, json } from "../_shared/http.ts";
import { callRule } from "../_shared/rpc.ts";

const kinds = new Set(["individual", "company"]);
const optionalText = (v: unknown) => v == null || typeof v === "string";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const admin = adminClient();
  const userId = await callerId(req, admin);
  if (!userId) return json({ error: "unauthorized" }, 401);

  const {
    applicationId, shopName, phone, governorate, businessKind, businessName,
    registrationNumber, idFrontPath, idBackPath, selfiePath,
  } = await req.json();
  if (
    typeof applicationId !== "string" || typeof shopName !== "string" ||
    typeof phone !== "string" || typeof governorate !== "string" ||
    !kinds.has(businessKind) || !optionalText(businessName) ||
    !optionalText(registrationNumber) || typeof idFrontPath !== "string" ||
    typeof idBackPath !== "string" || !optionalText(selfiePath)
  ) {
    return json({ error: "badRequest" }, 400);
  }
  return callRule(admin, "submit_seller_application", {
    p_id: applicationId,
    p_user_id: userId,
    p_shop_name: shopName,
    p_phone: phone,
    p_governorate: governorate,
    p_business_kind: businessKind,
    p_business_name: businessName ?? null,
    p_registration_number: registrationNumber ?? null,
    p_id_front_path: idFrontPath,
    p_id_back_path: idBackPath,
    p_selfie_path: selfiePath ?? null,
  });
});
