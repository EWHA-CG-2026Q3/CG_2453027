using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.Rendering;

// Each pair is a camera position and the point it looks at during the tour.
public class WishTour : MonoBehaviour
{
    public Camera view;
    public Mid_SceneWalker walker;
    public Volume nightGrade;
    public Vector3[] stops;
    public Vector3[] subjects;
    [Min(1)] public float secondsPerStop = 4;
    bool touring;
    float elapsed;
    Vector3 savedPosition;
    Quaternion savedRotation;
    float messageUntil;
    string message;

    void Update()
    {
        var keys = Keyboard.current;
        if (keys == null) return;
        if (keys.pKey.wasPressedThisFrame)
        {
            nightGrade.weight = nightGrade.weight > .5f ? 0 : 1;
            message = nightGrade.weight > 0 ? "기말 색 보정 ON" : "기말 색 보정 OFF";
            messageUntil = Time.unscaledTime + 2;
        }
        if (keys.cKey.wasPressedThisFrame)
        {
            if (touring) { EndTour(); return; }
            if (stops.Length < 2 || stops.Length != subjects.Length) return;
            savedPosition = view.transform.localPosition;
            savedRotation = view.transform.localRotation;
            walker.enabled = false;
            elapsed = 0;
            touring = true;
        }
        if (!touring) return;
        float progress = elapsed / secondsPerStop;
        if (progress >= stops.Length - 1) { EndTour(); return; }
        int i = Mathf.FloorToInt(progress);
        view.transform.position = Curve(stops, i, progress-i);
        view.transform.LookAt(Curve(subjects, i, progress-i));
        elapsed += Time.deltaTime;
    }

    // Catmull-Rom interpolates the chosen stops, including the close-up views.
    static Vector3 Curve(Vector3[] points, int i, float t)
    {
        Vector3 a=points[Mathf.Max(0,i-1)], b=points[i];
        Vector3 c=points[i+1], d=points[Mathf.Min(points.Length-1,i+2)];
        return .5f * (2*b + (c-a)*t + (2*a-5*b+4*c-d)*t*t + (3*b-a-3*c+d)*t*t*t);
    }

#if UNITY_EDITOR
    void OnDrawGizmosSelected()
    {
        if (Camera.current == null || Camera.current.cameraType != CameraType.SceneView ||
            stops == null || stops.Length < 2) return;

        var oldDepth = UnityEditor.Handles.zTest;
        var oldColor = UnityEditor.Handles.color;
        UnityEditor.Handles.zTest = UnityEngine.Rendering.CompareFunction.Always;
        var path = new Vector3[(stops.Length - 1) * 24 + 1];
        for (int i = 0; i < stops.Length - 1; i++)
            for (int j = 0; j < 24; j++)
                path[i * 24 + j] = Curve(stops, i, j / 24f);
        path[path.Length - 1] = stops[stops.Length - 1];
        UnityEditor.Handles.color = Color.black;
        UnityEditor.Handles.DrawAAPolyLine(7, path);
        UnityEditor.Handles.color = Color.cyan;
        UnityEditor.Handles.DrawAAPolyLine(4, path);
        var style = new GUIStyle(UnityEditor.EditorStyles.boldLabel);
        style.normal.textColor = Color.white;
        style.alignment = TextAnchor.MiddleCenter;
        var normal = Camera.current.transform.forward;
        for (int i = 0; i < stops.Length; i++)
        {
            float size = UnityEditor.HandleUtility.GetHandleSize(stops[i]) * .13f;
            UnityEditor.Handles.color = Color.cyan;
            UnityEditor.Handles.DrawSolidDisc(stops[i], normal, size);
            UnityEditor.Handles.color = Color.black;
            UnityEditor.Handles.DrawSolidDisc(stops[i], normal, size * .85f);
            UnityEditor.Handles.color = Color.white;
            UnityEditor.Handles.Label(stops[i], (i + 1).ToString(), style);
        }
        UnityEditor.Handles.color = oldColor;
        UnityEditor.Handles.zTest = oldDepth;
    }
#endif

    void EndTour()
    {
        view.transform.SetLocalPositionAndRotation(savedPosition, savedRotation);
        walker.enabled = true;
        touring = false;
    }

    void OnDisable() { if (touring) EndTour(); }

    void OnGUI()
    {
        if (Time.unscaledTime < messageUntil)
            GUI.Box(new Rect(12, 12, 156, 28), message);
    }
}
