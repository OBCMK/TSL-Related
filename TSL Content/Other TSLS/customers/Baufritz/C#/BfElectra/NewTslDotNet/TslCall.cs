namespace hsbSoft.Tsl.Baufritz
{
    using hsbSoft.Geometry;
    using hsbSoft.Collections;
    using hsbUtils;
    using hsbSoft.Formatters;

    public class TslCall
    {
        public TslCall()
        {
            // Translator Engine will have been set by hsbCAD.
            // Default form translator is being used.
        }

        public string[] TslDotNet1Method(string[] arIn)
        {
            // Do something with input array.

            // Create output array.
            return new string[0];
        }

        public static bool TslDotNet2Method(HsbMap mapIn, out HsbMap mapOut)
        {
            // Populate the output map.
            mapOut = null;

            using (ElectraForm form = new ElectraForm())
            {
                form.symbolRecords = mapIn;
                form.ShowDialog();
                mapOut = form.SelectedSymbols;
                if (mapOut!=null)
                    mapOut.WriteToFile("C:\\Temp\\BfElectra.xml", FormatterEngineType.Xml);
            }

            // Set return status.
            return true;
        }
    }
}
