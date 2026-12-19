using DV;
using HarmonyLib;
using System.Reflection;
using System.Collections.Generic;
using System.Reflection.Emit;



namespace DV_NoCrewVehicleSpawn
{

	[HarmonyPatch(typeof(CommsRadioController), nameof(CommsRadioController.UpdateModesAvailability))]
	internal static class CommsRadioController_UpdatesModesAvailabilityPatch
	{
		private static readonly MethodInfo stringEqualsMethod =
			AccessTools.Method(
				typeof(string),
				nameof(string.Equals),
				new[] {	typeof(string) }
			);
		[HarmonyTranspiler]
		public static IEnumerable<CodeInstruction> Transpile(IEnumerable<CodeInstruction> instructions)
		{
			var matcher = new CodeMatcher(instructions);


			matcher.MatchStartForward(new CodeMatch(OpCodes.Ldstr, "Career"),
						  new CodeMatch(OpCodes.Callvirt, stringEqualsMethod)
			);

			if (matcher.IsValid)
			{
				matcher.Advance(1);
				matcher.SetAndAdvance(OpCodes.Pop, null);

				// Discard both string operands and push false.
				matcher.Insert(
					new CodeInstruction(OpCodes.Pop),
					new CodeInstruction(OpCodes.Ldc_I4_0)
				);
			}

			return matcher.InstructionEnumeration();
		}
	}

}
