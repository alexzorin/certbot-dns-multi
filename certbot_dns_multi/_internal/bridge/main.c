#include <Python.h>

PyObject *lego_bridge_cmd(PyObject *, PyObject *);

int lego_bridge_parse_unicode_arg(PyObject *args, PyObject **obj)
{
    return PyArg_ParseTuple(args, "U", obj);
}

static struct PyMethodDef methods[] = {
    {"cmd", lego_bridge_cmd, METH_VARARGS},
    {NULL, NULL}};

static struct PyModuleDef module = {
    PyModuleDef_HEAD_INIT,
    "lego_bridge",
    NULL,
    -1,
    methods};

PyMODINIT_FUNC PyInit_lego_bridge(void)
{
    return PyModule_Create(&module);
}
