using UnityEngine;

// Sweep a circular section along a cubic Bezier. The handle and the loose cord
// both lie in the local XY plane, so the binormal stays stable at their apex.
[ExecuteAlways, RequireComponent(typeof(MeshFilter), typeof(MeshRenderer))]
public class WellCord : MonoBehaviour
{
    public Vector3 start, controlA, controlB, end;
    [Min(.001f)] public float radius = .018f;
    Mesh mesh;
    bool dirty;

    void OnEnable() => Rebuild();
    void OnValidate() => dirty = true;
    void Update() { if (dirty) Rebuild(); }

    void Rebuild()
    {
        dirty = false;
        const int steps = 32, sides = 8;
        if (!mesh) mesh = new Mesh { name = gameObject.name, hideFlags = HideFlags.DontSave };
        var vertices = new Vector3[(steps + 1) * (sides + 1)];
        var uv = new Vector2[vertices.Length];
        var faces = new int[steps * sides * 6];
        int face = 0;
        for (int i = 0; i <= steps; i++)
        {
            float t = i / (float)steps, u = 1 - t;
            Vector3 center = u*u*u*start + 3*u*u*t*controlA + 3*u*t*t*controlB + t*t*t*end;
            Vector3 tangent = (u*u*(controlA-start) + 2*u*t*(controlB-controlA) + t*t*(end-controlB)).normalized;
            Vector3 across = Vector3.Cross(Vector3.forward, tangent).normalized;
            Vector3 normal = Vector3.Cross(tangent, across);
            for (int j = 0; j <= sides; j++)
            {
                float angle = j * 2 * Mathf.PI / sides;
                int k = i * (sides + 1) + j;
                vertices[k] = center + radius * (across * Mathf.Cos(angle) + normal * Mathf.Sin(angle));
                uv[k] = new Vector2(j / (float)sides, t * 3);
                if (i == steps || j == sides) continue;
                int next = k + sides + 1;
                faces[face++] = k; faces[face++] = k+1; faces[face++] = next;
                faces[face++] = next; faces[face++] = k+1; faces[face++] = next+1;
            }
        }
        mesh.Clear();
        mesh.vertices = vertices;
        mesh.uv = uv;
        mesh.triangles = faces;
        mesh.RecalculateNormals();
        mesh.RecalculateTangents();
        GetComponent<MeshFilter>().sharedMesh = mesh;
    }

    void OnDestroy() { if (Application.isPlaying) Destroy(mesh); else DestroyImmediate(mesh); }
}
