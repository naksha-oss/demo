import com.here.naksha.lib.view.View
import com.here.naksha.lib.view.ViewLayer
import com.here.naksha.lib.view.ViewLayerCollection
import naksha.model.IStorage
import naksha.model.request.ReadFeatures
import naksha.model.request.SuccessResponse

class ViewDemo {
  fun demo(storage: IStorage, catalogId: String, baseCollectionId: String, deltaCollectionId: String): SuccessResponse {
    val base = ViewLayer(storage, catalogId, baseCollectionId)
    val delta = ViewLayer(storage, catalogId, deltaCollectionId)
    val view = View(ViewLayerCollection("demo_view", delta, base))

    view.newReadSession().use { session ->
      val response = session.executeRead(ReadFeatures().withCollectionId("demo_view"))
      check(response is SuccessResponse) { response }
      return response
    }
  }
}
