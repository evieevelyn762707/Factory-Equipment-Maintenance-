import { describe, expect, it } from "vitest";

const accounts = simnet.getAccounts();
const deployer = accounts.get("deployer")!;
const user1 = accounts.get("wallet_1")!;
const user2 = accounts.get("wallet_2")!;

describe("Factory Equipment Maintenance Tests", () => {
  it("registers a new factory successfully", () => {
    const { result } = simnet.callPublicFn("stx-factory-equipment", "register-factory", 
      [Cl.stringUtf8("Test Factory"), Cl.stringUtf8("Lagos"), Cl.stringUtf8("Manufacturing")], deployer);
    expect(result).toBeOk(Cl.uint(1));
  });

  it("registers a technician successfully", () => {
    const { result } = simnet.callPublicFn("stx-factory-equipment", "register-technician",
      [Cl.stringUtf8("John Doe"), Cl.list([Cl.stringUtf8("motors")]), Cl.stringAscii("senior")], user1);
    expect(result).toBeOk(Cl.bool(true));
  });

  it("prevents duplicate technician registration", () => {
    simnet.callPublicFn("stx-factory-equipment", "register-technician",
      [Cl.stringUtf8("John Doe"), Cl.list([Cl.stringUtf8("motors")]), Cl.stringAscii("senior")], user1);
    const { result } = simnet.callPublicFn("stx-factory-equipment", "register-technician",
      [Cl.stringUtf8("John Doe"), Cl.list([Cl.stringUtf8("pumps")]), Cl.stringAscii("junior")], user1);
    expect(result).toBeErr(Cl.uint(402));
  });

  it("adds equipment to factory", () => {
    simnet.callPublicFn("stx-factory-equipment", "register-factory",
      [Cl.stringUtf8("Test Factory"), Cl.stringUtf8("Lagos"), Cl.stringUtf8("Manufacturing")], deployer);
    const { result } = simnet.callPublicFn("stx-factory-equipment", "add-equipment",
      [Cl.uint(1), Cl.stringUtf8("Motor A"), Cl.stringUtf8("motor"), Cl.stringUtf8("Siemens"),
       Cl.stringAscii("M100"), Cl.stringAscii("SN12345"), Cl.stringAscii("high"), 
       Cl.stringUtf8("Floor 1"), Cl.stringAscii("hash123")], deployer);
    expect(result).toBeOk(Cl.uint(1));
  });

  it("prevents unauthorized equipment addition", () => {
    simnet.callPublicFn("stx-factory-equipment", "register-factory",
      [Cl.stringUtf8("Test Factory"), Cl.stringUtf8("Lagos"), Cl.stringUtf8("Manufacturing")], deployer);
    const { result } = simnet.callPublicFn("stx-factory-equipment", "add-equipment",
      [Cl.uint(1), Cl.stringUtf8("Motor B"), Cl.stringUtf8("motor"), Cl.stringUtf8("ABB"),
       Cl.stringAscii("M200"), Cl.stringAscii("SN54321"), Cl.stringAscii("medium"),
       Cl.stringUtf8("Floor 2"), Cl.stringAscii("hash456")], user1);
    expect(result).toBeErr(Cl.uint(403));
  });

  it("records sensor reading and detects anomaly", () => {
    simnet.callPublicFn("stx-factory-equipment", "register-factory",
      [Cl.stringUtf8("Factory"), Cl.stringUtf8("Lagos"), Cl.stringUtf8("Auto")], deployer);
    simnet.callPublicFn("stx-factory-equipment", "add-equipment",
      [Cl.uint(1), Cl.stringUtf8("Pump"), Cl.stringUtf8("pump"), Cl.stringUtf8("Grundfos"),
       Cl.stringAscii("P100"), Cl.stringAscii("SN999"), Cl.stringAscii("critical"),
       Cl.stringUtf8("Bay 3"), Cl.stringAscii("hash789")], deployer);
    const { result } = simnet.callPublicFn("stx-factory-equipment", "record-sensor-reading",
      [Cl.uint(1), Cl.uint(1500), Cl.uint(200), Cl.uint(3000), Cl.uint(85), Cl.uint(5000), Cl.uint(1800)], user1);
    expect(result).toBeOk(Cl.uint(1));
  });
});