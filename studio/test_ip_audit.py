import hashlib,json,pathlib,tempfile,unittest
from ip_audit import inventory

class AuditTests(unittest.TestCase):
    def test_unknown_and_mutated_assets_block(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=pathlib.Path(tmp)
            path=root/"studio/assets/art/logo.webp"
            path.parent.mkdir(parents=True)
            path.write_bytes(b"original")
            registry={"entries":[],"manual_gates":{}}
            report=inventory(root,registry,root/"build")
            self.assertFalse(report["commercial_gate_passed"])
            self.assertEqual(report["records"][0]["status"],"unregistered")
            item={k:"test evidence only" for k in ("source","rights_holder","license","evidence","reviewer","review_date","commercial_scope","attribution")}
            item.update(path="studio/assets/art/logo.webp",status="approved",sha256=hashlib.sha256(b"original").hexdigest())
            registry["entries"]=[item]
            self.assertEqual(inventory(root,registry,root/"build")["records"][0]["status"],"approved")
            path.write_bytes(b"changed")
            self.assertEqual(inventory(root,registry,root/"build")["records"][0]["status"],"review_invalid_or_changed")
            item["sha256"]=hashlib.sha256(b"changed").hexdigest()
            item["evidence"]=""
            self.assertEqual(inventory(root,registry,root/"build")["records"][0]["status"],"review_invalid_or_changed")

if __name__=="__main__": unittest.main()
