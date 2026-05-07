using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace hsbSoft.Tsl.BFAecSpace
{
    using System;
    using System.Runtime.InteropServices;

    using Autodesk.AutoCAD.Interop;
    using Autodesk.AEC.Interop.ArchBase;
    using Autodesk.AEC.Interop.Base;

    using hsbSoft.Collections;
    using hsbSoft.Geometry;
    using System.Windows.Forms;

    public class BFSpace
    {
        private static AcadApplication acadApp;

        public static bool GetSpaceProfile(HsbMap mapIn, out HsbMap mapOut)
        {
            HsbMap errorsMap = new HsbMap(MapType.List);
            mapOut = new HsbMap(MapType.List);

            string handle = null;

            // Lets see if we have been given a handle.
            if (mapIn.ContainsKey("HANDLE"))
            {
                handle = mapIn.GetString("HANDLE");
            }
            else
            {
                AddError(errorsMap, "3", "HANDLE parameter not specified.");
                mapOut.Add("ERRORS", errorsMap);
                return false;
            }

            if (handle.Trim() == string.Empty)
            {
                AddError(errorsMap, "4", "Invalid handle");
                mapOut.Add("ERRORS", errorsMap);
                return false;
            }

            // We will cache the link to the application.
            if (acadApp == null)
            {
                try
                {
                    acadApp = (AcadApplication)Marshal.GetActiveObject("AutoCAD.Application");
                }
                catch (Exception e)
                {
                    AddError(errorsMap, "2", e.Message);
                    mapOut.Add("ERRORS", errorsMap);
                    return false;
                }
            }
            // This means we cannot get an intance of autocad.
            if (acadApp == null)
            {
                AddError(errorsMap, "1", "Unable to get instance of AutoCad.");
                mapOut.Add("ERRORS", errorsMap);
                return false;
            }

            // Now do something, finally !
            AecSpace space = acadApp.ActiveDocument.HandleToObject(handle) as AecSpace;
            if (space == null)
            {
                AddError(errorsMap, "5", string.Format("Handle '{0}' does not reference an AecSpace Entity.", handle));
                mapOut.Add("ERRORS", errorsMap);
                return false;
            }

            // No, really, we will actually do something now!
            // I am assume that the entity is specified in WCS from the origin specified in Location.
            double[] locationValues = space.Location as double[];
            Point3d location = new Point3d(locationValues[0], locationValues[1], locationValues[2]);
            CoordSys cs = new CoordSys(location, Vector3d.WorldX, Vector3d.WorldY, Vector3d.WorldZ);

            // rotate by space rotation - funny aec space
            cs.TransformBy(CoordSys.NewRotation(space.Rotation, Vector3d.WorldZ, location));

            // Let's get the floor profile.
            HsbMap profilesMap = new HsbMap(MapType.List);
            AecProfile profile = space.GetProfile(AecSpaceProfileType.aecSpaceProfileTypeFloor);
            foreach (IAecRing ring in profile.Rings)
            {
                double[] pointValues = ring.Coordinates as double[];
                PLine pLine = new PLine();
                for (int i = 0; i < pointValues.Length; i += 2)
                {
                    pLine.AddVertex(new Point3d(pointValues[i], pointValues[i + 1], 0));
                }
                pLine.Close();
                pLine.TransformBy(cs);
                HsbMap profileMap = new HsbMap(MapType.Object);
                profileMap.Add("PLINE", pLine, TransformationType.Transformable);
                profileMap.Add("VOID", ring.Void ? 1 : 0);
                profilesMap.Add("PROFILE", profileMap);
            }
            mapOut.Add("roomName", space.Name.ToString(),false);
            mapOut.Add("PROFILE[]", profilesMap);
            return true;
        }

        private static void AddError(HsbMap errorsMap, string code, string description)
        {
            HsbMap errorMap = new HsbMap(MapType.Object);
            errorMap.Add("CODE", code, false);
            errorMap.Add("DESCRIPTION", description, false);
            errorsMap.Add("ERROR", errorMap);
        }
    }
}
