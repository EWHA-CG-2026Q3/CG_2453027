using System.Collections.Generic;
using UnityEngine;

// Separate vertices at each stave edge keep the wood faceted and the UVs independent.
[ExecuteAlways, RequireComponent(typeof(MeshFilter), typeof(MeshRenderer))]
public class WishBucket : MonoBehaviour
{
    [Range(8, 24)] public int staves = 14;
    Mesh mesh;
    int builtStaves;
    readonly List<Vector3> vertices = new();
    readonly List<Vector2> uv = new();
    readonly List<int> wood = new();
    readonly List<int> brass = new();

    void OnEnable() => Build();
    void Update() { if (builtStaves != staves) Build(); }

    void Build()
    {
        if (!mesh) mesh = new Mesh { name = "Bucket", hideFlags = HideFlags.DontSave };
        vertices.Clear();
        uv.Clear();
        wood.Clear();
        brass.Clear();
        builtStaves = staves;
        int count = Mathf.Clamp(staves, 8, 24);
        for (int i = 0; i < count; i++)
        {
            float a = 2 * Mathf.PI * i / count;
            float b = 2 * Mathf.PI * (i + 1) / count;
            Strip(a, b, .16f, 0, .23f, .35f, wood);
            Strip(a, b, .23f, .35f, .208f, .35f, brass);
            Strip(a, b, .208f, .35f, .145f, .03f, wood);
            int floor = vertices.Count;
            vertices.AddRange(new[] { Vector3.up * .03f, Point(.145f,.03f,b), Point(.145f,.03f,a) });
            uv.AddRange(new[] { Vector2.one * .5f, Vector2.right, Vector2.up });
            wood.AddRange(new[] { floor, floor + 1, floor + 2 });
            Strip(a, b, .171f, .045f, .177f, .075f, brass);
            Strip(a, b, .216f, .27f, .223f, .305f, brass);
        }
        mesh.Clear();
        mesh.SetVertices(vertices);
        mesh.SetUVs(0, uv);
        mesh.subMeshCount = 2;
        mesh.SetTriangles(wood, 0);
        mesh.SetTriangles(brass, 1);
        mesh.RecalculateNormals();
        mesh.RecalculateTangents();
        mesh.RecalculateBounds();
        GetComponent<MeshFilter>().sharedMesh = mesh;
    }

    static Vector3 Point(float r, float y, float a) => new(r * Mathf.Cos(a), y, r * Mathf.Sin(a));

    void Strip(float a, float b, float r0, float y0, float r1, float y1, List<int> faces)
    {
        Quad(Point(r0,y0,a), Point(r1,y1,a), Point(r1,y1,b), Point(r0,y0,b), faces);
    }

    void Quad(Vector3 a, Vector3 b, Vector3 c, Vector3 d, List<int> faces)
    {
        int i = vertices.Count;
        vertices.AddRange(new[]{ a,b,c,d });
        uv.AddRange(new[]{ Vector2.zero, Vector2.up, Vector2.one, Vector2.right });
        faces.AddRange(new[]{ i,i+1,i+2,i,i+2,i+3 });
    }

    void OnDestroy() { if (Application.isPlaying) Destroy(mesh); else DestroyImmediate(mesh); }
}
